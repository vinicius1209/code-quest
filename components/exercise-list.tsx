"use client"

import { useState } from "react"
import { ExerciseCard } from "@/components/exercise-card"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Progress } from "@/components/ui/progress"
import { createClient } from "@/lib/supabase/client"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import type { ModuleExercise, UserExerciseProgress } from "@/lib/types"
import { Trophy, Target, Sparkles } from "lucide-react"

interface ExerciseListProps {
  moduleId: string
  exercises: ModuleExercise[]
  userProgress: UserExerciseProgress[]
  onModuleComplete?: () => void
}

export function ExerciseList({ moduleId, exercises, userProgress, onModuleComplete }: ExerciseListProps) {
  const [completedExercises, setCompletedExercises] = useState<Set<string>>(
    new Set(userProgress.filter((p) => p.completed).map((p) => p.exercise_id))
  )
  const router = useRouter()

  const sortedExercises = [...exercises].sort((a, b) => a.order_index - b.order_index)
  const totalExercises = exercises.length
  const completedCount = completedExercises.size
  const progressPercentage = (completedCount / totalExercises) * 100

  const isExerciseLocked = (exercise: ModuleExercise): boolean => {
    // First exercise is always unlocked
    if (exercise.order_index === 1) return false

    // Check if previous exercise is completed
    const previousExercise = sortedExercises.find((e) => e.order_index === exercise.order_index - 1)
    return previousExercise ? !completedExercises.has(previousExercise.id) : false
  }

  const handleExerciseSuccess = async (exerciseId: string) => {
    if (completedExercises.has(exerciseId)) return

    const supabase = createClient()
    const {
      data: { user },
    } = await supabase.auth.getUser()

    if (!user) return

    const exercise = exercises.find((e) => e.id === exerciseId)
    if (!exercise) return

    // Ensure user exists in users table (fallback for users created before trigger)
    const { data: existingUser } = await supabase.from("users").select("id").eq("id", user.id).maybeSingle()

    if (!existingUser) {
      const username = user.email?.split("@")[0] || "user"
      await supabase.from("users").insert({
        id: user.id,
        username: username,
        xp: 0,
        level: 1,
      })
    }

    // Check if progress exists
    const { data: existingProgress, error: progressFetchError } = await supabase
      .from("user_exercise_progress")
      .select("*")
      .eq("user_id", user.id)
      .eq("exercise_id", exerciseId)
      .maybeSingle()

    if (progressFetchError) {
      console.error("Error fetching exercise progress:", progressFetchError)
    }

    if (existingProgress) {
      // Update existing progress
      const { error: updateError } = await supabase
        .from("user_exercise_progress")
        .update({
          completed: true,
          completed_at: new Date().toISOString(),
          attempts: existingProgress.attempts + 1,
        })
        .eq("id", existingProgress.id)

      if (updateError) {
        console.error("Error updating exercise progress:", updateError)
        return
      }
    } else {
      // Create new progress
      const { error: insertError } = await supabase.from("user_exercise_progress").insert({
        user_id: user.id,
        exercise_id: exerciseId,
        completed: true,
        completed_at: new Date().toISOString(),
        attempts: 1,
      })

      if (insertError) {
        console.error("Error inserting exercise progress:", insertError)
        return
      }
    }

    // Update user XP
    const { data: userData, error: userFetchError } = await supabase
      .from("users")
      .select("xp, level")
      .eq("id", user.id)
      .single()

    if (userFetchError) {
      console.error("Error fetching user data:", userFetchError)
      return
    }

    if (userData) {
      const newXp = userData.xp + exercise.xp_reward
      const newLevel = Math.floor(newXp / 100) + 1

      const { error: xpUpdateError } = await supabase
        .from("users")
        .update({
          xp: newXp,
          level: newLevel,
        })
        .eq("id", user.id)

      if (xpUpdateError) {
        console.error("Error updating user XP:", xpUpdateError)
        return
      }

      console.log(`✅ XP updated! ${userData.xp} → ${newXp} (+${exercise.xp_reward} XP)`)

      // Show XP gain notification
      toast.success(`+${exercise.xp_reward} XP`, {
        description: `Novo total: ${newXp} XP`,
        icon: <Sparkles className="w-4 h-4" />,
      })

      // Check for new achievements
      const { data: achievements } = await supabase.from("achievements").select("*")
      const { data: unlockedAchievements } = await supabase
        .from("user_achievements")
        .select("achievement_id")
        .eq("user_id", user.id)

      const unlockedIds = new Set(unlockedAchievements?.map((ua) => ua.achievement_id) || [])

      const toUnlock = achievements?.filter((achievement) => {
        return !unlockedIds.has(achievement.id) && newXp >= achievement.xp_required
      })

      if (toUnlock && toUnlock.length > 0) {
        const newAchievements = toUnlock.map((achievement) => ({
          user_id: user.id,
          achievement_id: achievement.id,
        }))

        const { error: achievementError } = await supabase.from("user_achievements").insert(newAchievements)

        if (achievementError) {
          console.error("Error unlocking achievements:", achievementError)
        } else {
          console.log(`🏆 Unlocked ${toUnlock.length} new achievement(s)!`)

          // Show achievement notifications
          toUnlock.forEach((achievement) => {
            toast.success(`Conquista Desbloqueada!`, {
              description: `${achievement.icon} ${achievement.name}`,
              icon: <Trophy className="w-4 h-4" />,
              duration: 5000,
            })
          })
        }
      }
    }

    // Update local state
    setCompletedExercises((prev) => new Set([...prev, exerciseId]))

    // Check if all exercises are completed
    const newCompletedCount = completedExercises.size + 1
    if (newCompletedCount === totalExercises) {
      // Mark module as complete
      const { data: moduleProgress } = await supabase
        .from("user_progress")
        .select("*")
        .eq("user_id", user.id)
        .eq("module_id", moduleId)
        .maybeSingle()

      if (moduleProgress) {
        const { error: updateModuleError } = await supabase
          .from("user_progress")
          .update({
            completed: true,
            completed_at: new Date().toISOString(),
          })
          .eq("id", moduleProgress.id)

        if (updateModuleError) {
          console.error("Error updating module progress:", updateModuleError)
        } else {
          console.log("🎉 Module completed!")
        }
      } else {
        const { error: insertModuleError } = await supabase.from("user_progress").insert({
          user_id: user.id,
          module_id: moduleId,
          completed: true,
          completed_at: new Date().toISOString(),
        })

        if (insertModuleError) {
          console.error("Error inserting module progress:", insertModuleError)
        } else {
          console.log("🎉 Module completed!")
        }
      }

      onModuleComplete?.()
    }

    router.refresh()
  }

  return (
    <div className="space-y-6">
      {/* Progress Overview */}
      <Card className="border-2 border-border pixel-shadow bg-accent/20">
        <CardHeader>
          <CardTitle className="text-lg flex items-center gap-2">
            <Target className="w-5 h-5" />
            Progresso dos Exercícios
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="space-y-2">
            <div className="flex items-center justify-between text-sm">
              <span className="font-medium">
                {completedCount} de {totalExercises} exercícios completos
              </span>
              <span className="font-bold">{Math.round(progressPercentage)}%</span>
            </div>
            <Progress value={progressPercentage} className="h-3 border-2 border-border pixel-shadow-sm" />
          </div>

          {completedCount === totalExercises && (
            <div className="flex items-center gap-2 p-3 bg-green-50 border-2 border-green-600 rounded pixel-shadow-sm">
              <Trophy className="w-5 h-5 text-green-600" />
              <span className="text-sm font-bold text-green-700">
                Parabéns! Você completou todos os exercícios deste módulo!
              </span>
            </div>
          )}
        </CardContent>
      </Card>

      {/* Exercise List */}
      <div className="space-y-4">
        {sortedExercises.map((exercise) => (
          <ExerciseCard
            key={exercise.id}
            exercise={exercise}
            isLocked={isExerciseLocked(exercise)}
            isCompleted={completedExercises.has(exercise.id)}
            onSuccess={handleExerciseSuccess}
          />
        ))}
      </div>
    </div>
  )
}
