"use client"

import { useState, useEffect } from "react"
import { CodeEditor } from "@/components/code-editor"
import { LearningSection } from "@/components/learning-section"
import { createClient } from "@/lib/supabase/client"
import { useRouter } from "next/navigation"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { ArrowLeft } from "lucide-react"
import Link from "next/link"
import type { LearningContent } from "@/lib/types"

interface ModuleClientProps {
  moduleId: string
  codeTemplate: string
  expectedOutput: string
  xpReward: number
  isCompleted: boolean
  learningContent?: LearningContent
}

export function ModuleClient({
  moduleId,
  codeTemplate,
  expectedOutput,
  xpReward,
  isCompleted,
  learningContent,
}: ModuleClientProps) {
  const [isPyodideLoaded, setIsPyodideLoaded] = useState(false)
  const [completed, setCompleted] = useState(isCompleted)
  const router = useRouter()

  useEffect(() => {
    // Load Pyodide script
    const script = document.createElement("script")
    script.src = "https://cdn.jsdelivr.net/pyodide/v0.24.1/full/pyodide.js"
    script.async = true
    script.onload = () => {
      setIsPyodideLoaded(true)
    }
    document.body.appendChild(script)

    return () => {
      document.body.removeChild(script)
    }
  }, [])

  const handleSuccess = async () => {
    if (completed) return

    const supabase = createClient()
    const {
      data: { user },
    } = await supabase.auth.getUser()

    if (!user) return

    const { data: existingProgress } = await supabase
      .from("user_progress")
      .select("*")
      .eq("user_id", user.id)
      .eq("module_id", moduleId)
      .maybeSingle()

    if (existingProgress) {
      // Update existing progress
      await supabase
        .from("user_progress")
        .update({
          completed: true,
          completed_at: new Date().toISOString(),
        })
        .eq("id", existingProgress.id)
    } else {
      // Create new progress
      await supabase.from("user_progress").insert({
        user_id: user.id,
        module_id: moduleId,
        completed: true,
        completed_at: new Date().toISOString(),
      })
    }

    // Update user XP
    const { data: userData } = await supabase.from("users").select("xp, level").eq("id", user.id).single()

    if (userData) {
      const newXp = userData.xp + xpReward
      const newLevel = Math.floor(newXp / 100) + 1

      await supabase
        .from("users")
        .update({
          xp: newXp,
          level: newLevel,
        })
        .eq("id", user.id)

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

        await supabase.from("user_achievements").insert(newAchievements)
      }
    }

    setCompleted(true)
    router.refresh()
  }

  if (!isPyodideLoaded) {
    return (
      <Card className="border-2 border-border pixel-shadow">
        <CardHeader>
          <CardTitle>Carregando ambiente Python...</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="flex items-center justify-center py-8">
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
          </div>
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-4">
      <Button asChild variant="outline" className="pixel-shadow bg-transparent">
        <Link href="/modules">
          <ArrowLeft className="w-4 h-4 mr-2" />
          Voltar aos Módulos
        </Link>
      </Button>

      {learningContent && <LearningSection content={learningContent} />}

      <CodeEditor initialCode={codeTemplate} expectedOutput={expectedOutput} onSuccess={handleSuccess} />

      {completed && (
        <Card className="border-2 border-green-600 pixel-shadow bg-green-50">
          <CardContent className="pt-6">
            <p className="text-center text-green-700 font-bold">
              Módulo completo! Você ganhou {xpReward} XP. Continue para o próximo desafio!
            </p>
          </CardContent>
        </Card>
      )}
    </div>
  )
}
