import { redirect } from "next/navigation"
import { createClient } from "@/lib/supabase/server"
import { Navbar } from "@/components/navbar"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { LearningSection } from "@/components/learning-section"
import { ExerciseList } from "@/components/exercise-list"
import { PyodideProvider } from "@/components/pyodide-provider"
import { ArrowLeft } from "lucide-react"
import Link from "next/link"
import type { Module, ModuleExercise, UserExerciseProgress } from "@/lib/types"

export default async function ModulePage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params
  const supabase = await createClient()

  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user) {
    redirect("/auth/login")
  }

  // Fetch module
  const { data: module } = await supabase.from("modules").select("*").eq("id", id).single()

  if (!module) {
    redirect("/modules")
  }

  // Check if user has access (previous module completed or first module)
  const { data: allModules } = await supabase.from("modules").select("*").order("order_index", { ascending: true })

  const moduleIndex = allModules?.findIndex((m: Module) => m.id === id) || 0

  if (moduleIndex > 0) {
    const previousModule = allModules?.[moduleIndex - 1]
    const { data: previousProgress } = await supabase
      .from("user_progress")
      .select("*")
      .eq("user_id", user.id)
      .eq("module_id", previousModule.id)
      .single()

    if (!previousProgress?.completed) {
      redirect("/modules")
    }
  }

  // Fetch user progress for this module
  const { data: progress } = await supabase
    .from("user_progress")
    .select("*")
    .eq("user_id", user.id)
    .eq("module_id", id)
    .maybeSingle()

  // Fetch module exercises
  const { data: exercises } = await supabase
    .from("module_exercises")
    .select("*")
    .eq("module_id", id)
    .order("order_index", { ascending: true })

  // Fetch user exercise progress
  const { data: exerciseProgress } = await supabase
    .from("user_exercise_progress")
    .select("*")
    .eq("user_id", user.id)

  const moduleExercises = (exercises || []) as ModuleExercise[]
  const userExerciseProgress = (exerciseProgress || []) as UserExerciseProgress[]

  // Filter progress for this module's exercises
  const moduleExerciseIds = new Set(moduleExercises.map((e) => e.id))
  const filteredProgress = userExerciseProgress.filter((p) => moduleExerciseIds.has(p.exercise_id))

  return (
    <div className="min-h-screen bg-background">
      <Navbar />
      <div className="max-w-4xl mx-auto p-6 space-y-6">
        <Card className="border-2 border-border pixel-shadow">
          <CardHeader>
            <div className="flex items-start justify-between">
              <div className="space-y-1">
                <CardTitle className="text-2xl">{module.title}</CardTitle>
                <CardDescription>{module.description}</CardDescription>
              </div>
              <Badge variant="secondary" className="pixel-shadow-sm">
                +{module.xp_reward} XP
              </Badge>
            </div>
          </CardHeader>
          <CardContent>
            <div className="flex items-center gap-2">
              <Badge variant="outline">Nível {module.difficulty_level}</Badge>
              {progress?.completed && <Badge className="bg-green-600 text-white">Completo</Badge>}
            </div>
          </CardContent>
        </Card>

        <Button asChild variant="outline" className="pixel-shadow bg-transparent">
          <Link href="/modules">
            <ArrowLeft className="w-4 h-4 mr-2" />
            Voltar aos Módulos
          </Link>
        </Button>

        {module.learning_content && <LearningSection content={module.learning_content} />}

        <PyodideProvider>
          <ExerciseList
            moduleId={module.id}
            exercises={moduleExercises}
            userProgress={filteredProgress}
          />
        </PyodideProvider>
      </div>
    </div>
  )
}
