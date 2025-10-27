import { redirect } from "next/navigation"
import { createClient } from "@/lib/supabase/server"
import { Navbar } from "@/components/navbar"
import { XpBar } from "@/components/xp-bar"
import { StatsCard } from "@/components/stats-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { BookOpen, Trophy, Target, TrendingUp } from "lucide-react"
import Link from "next/link"
import type { Module, UserProgress } from "@/lib/types"

export default async function DashboardPage() {
  const supabase = await createClient()

  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user) {
    redirect("/auth/login")
  }

  // Fetch user data
  const { data: userData } = await supabase.from("users").select("*").eq("id", user.id).single()

  // Fetch user progress
  const { data: progress } = await supabase.from("user_progress").select("*").eq("user_id", user.id)

  const completedModules = progress?.filter((p: UserProgress) => p.completed).length || 0

  // Fetch total modules
  const { data: modules } = await supabase.from("modules").select("*")
  const totalModules = modules?.length || 0

  // Fetch user achievements
  const { data: userAchievements } = await supabase.from("user_achievements").select("*").eq("user_id", user.id)

  const { data: totalAchievements } = await supabase.from("achievements").select("id")

  // Get next module to complete
  const { data: allModules } = await supabase.from("modules").select("*").order("order_index", { ascending: true })

  const progressMap = new Map(progress?.map((p: UserProgress) => [p.module_id, p]) || [])

  const nextModule = allModules?.find((module: Module, index: number) => {
    const isCompleted = progressMap.get(module.id)?.completed || false
    const isUnlocked = index === 0 || progressMap.get(allModules[index - 1].id)?.completed || false
    return !isCompleted && isUnlocked
  })

  return (
    <div className="min-h-screen bg-background">
      <Navbar />
      <div className="max-w-7xl mx-auto p-6 space-y-6">
        <div className="space-y-2">
          <h1 className="text-3xl font-bold">Olá, {userData?.username}!</h1>
          <p className="text-muted-foreground">Continue sua jornada de aprendizado</p>
        </div>

        <div className="grid gap-6 md:grid-cols-2">
          <XpBar currentXp={userData?.xp || 0} level={userData?.level || 1} />

          <div className="grid grid-cols-2 gap-4">
            <StatsCard
              title="Módulos"
              value={`${completedModules}/${totalModules}`}
              icon={BookOpen}
              description="Completos"
            />
            <StatsCard
              title="Conquistas"
              value={`${userAchievements?.length || 0}/${totalAchievements?.length || 0}`}
              icon={Trophy}
              description="Desbloqueadas"
            />
          </div>
        </div>

        {nextModule && (
          <Card className="border-2 border-border pixel-shadow">
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Target className="w-5 h-5" />
                Próximo Desafio
              </CardTitle>
              <CardDescription>Continue de onde parou</CardDescription>
            </CardHeader>
            <CardContent className="space-y-4">
              <div>
                <h3 className="font-bold text-lg">{nextModule.title}</h3>
                <p className="text-sm text-muted-foreground">{nextModule.description}</p>
              </div>
              <Button
                asChild
                className="pixel-shadow hover:translate-y-[-2px] active:translate-y-[2px] transition-transform"
              >
                <Link href={`/modules/${nextModule.id}`}>Começar Módulo</Link>
              </Button>
            </CardContent>
          </Card>
        )}

        <div className="grid gap-6 md:grid-cols-2">
          <Card className="border-2 border-border pixel-shadow">
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <TrendingUp className="w-5 h-5" />
                Progresso Geral
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="space-y-2">
                <div className="flex justify-between text-sm">
                  <span>Módulos Completos</span>
                  <span className="font-bold">
                    {completedModules}/{totalModules}
                  </span>
                </div>
                <div className="w-full bg-muted rounded-full h-2 border-2 border-border">
                  <div
                    className="bg-primary h-full rounded-full transition-all"
                    style={{ width: `${(completedModules / totalModules) * 100}%` }}
                  />
                </div>
              </div>
              <Button asChild variant="outline" className="w-full pixel-shadow bg-transparent">
                <Link href="/modules">Ver Todos os Módulos</Link>
              </Button>
            </CardContent>
          </Card>

          <Card className="border-2 border-border pixel-shadow">
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Trophy className="w-5 h-5" />
                Conquistas Recentes
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="space-y-2">
                <div className="flex justify-between text-sm">
                  <span>Desbloqueadas</span>
                  <span className="font-bold">
                    {userAchievements?.length || 0}/{totalAchievements?.length || 0}
                  </span>
                </div>
                <div className="w-full bg-muted rounded-full h-2 border-2 border-border">
                  <div
                    className="bg-primary h-full rounded-full transition-all"
                    style={{
                      width: `${((userAchievements?.length || 0) / (totalAchievements?.length || 1)) * 100}%`,
                    }}
                  />
                </div>
              </div>
              <Button asChild variant="outline" className="w-full pixel-shadow bg-transparent">
                <Link href="/achievements">Ver Todas as Conquistas</Link>
              </Button>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  )
}
