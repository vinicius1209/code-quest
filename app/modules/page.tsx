import { redirect } from "next/navigation"
import { createClient } from "@/lib/supabase/server"
import { Navbar } from "@/components/navbar"
import Link from "next/link"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { CheckCircle2, Lock } from "lucide-react"
import type { Module, UserProgress } from "@/lib/types"

export default async function ModulesPage() {
  const supabase = await createClient()

  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user) {
    redirect("/auth/login")
  }

  // Fetch all modules
  const { data: modules } = await supabase.from("modules").select("*").order("order_index", { ascending: true })

  // Fetch user progress
  const { data: progress } = await supabase.from("user_progress").select("*").eq("user_id", user.id)

  const progressMap = new Map(progress?.map((p: UserProgress) => [p.module_id, p]) || [])

  // Determine which modules are unlocked
  const modulesWithStatus = modules?.map((module: Module, index: number) => {
    const userProgress = progressMap.get(module.id)
    const isCompleted = userProgress?.completed || false

    // First module is always unlocked, others require previous completion
    const isUnlocked = index === 0 || progressMap.get(modules[index - 1].id)?.completed || false

    return {
      ...module,
      isCompleted,
      isUnlocked,
    }
  })

  return (
    <div className="min-h-screen bg-background">
      <Navbar />
      <div className="max-w-4xl mx-auto p-6 space-y-6">
        <div className="space-y-2">
          <h1 className="text-3xl font-bold">Módulos de Aprendizado</h1>
          <p className="text-muted-foreground">Complete os módulos em ordem para desbloquear novos desafios</p>
        </div>

        <div className="grid gap-4">
          {modulesWithStatus?.map((module) => (
            <Link
              key={module.id}
              href={module.isUnlocked ? `/modules/${module.id}` : "#"}
              className={module.isUnlocked ? "" : "pointer-events-none"}
            >
              <Card
                className={`border-2 border-border pixel-shadow transition-transform hover:translate-y-[-2px] ${
                  !module.isUnlocked ? "opacity-50" : ""
                }`}
              >
                <CardHeader>
                  <div className="flex items-start justify-between">
                    <div className="space-y-1">
                      <CardTitle className="flex items-center gap-2">
                        {module.title}
                        {module.isCompleted && <CheckCircle2 className="w-5 h-5 text-green-600" />}
                        {!module.isUnlocked && <Lock className="w-5 h-5 text-muted-foreground" />}
                      </CardTitle>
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
                    {module.isCompleted && <Badge className="bg-green-600 text-white">Completo</Badge>}
                    {!module.isUnlocked && <Badge variant="secondary">Bloqueado</Badge>}
                  </div>
                </CardContent>
              </Card>
            </Link>
          ))}
        </div>
      </div>
    </div>
  )
}
