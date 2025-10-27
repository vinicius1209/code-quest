import { redirect } from "next/navigation"
import { createClient } from "@/lib/supabase/server"
import { Navbar } from "@/components/navbar"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Calendar, Mail, Trophy, BookOpen, Zap } from "lucide-react"
import type { UserProgress } from "@/lib/types"

export default async function ProfilePage() {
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
  const { data: userAchievements } = await supabase
    .from("user_achievements")
    .select("*, achievements(*)")
    .eq("user_id", user.id)
    .order("unlocked_at", { ascending: false })

  const { data: totalAchievements } = await supabase.from("achievements").select("id")

  // Calculate completion percentage
  const completionPercentage = totalModules > 0 ? Math.round((completedModules / totalModules) * 100) : 0

  return (
    <div className="min-h-screen bg-background">
      <Navbar />
      <div className="max-w-4xl mx-auto p-6 space-y-6">
        <Card className="border-2 border-border pixel-shadow">
          <CardHeader>
            <div className="flex items-start justify-between">
              <div className="space-y-1">
                <CardTitle className="text-2xl">{userData?.username}</CardTitle>
                <CardDescription className="flex items-center gap-2">
                  <Mail className="w-4 h-4" />
                  {user.email}
                </CardDescription>
              </div>
              <Badge className="text-lg px-4 py-2 pixel-shadow">Nível {userData?.level || 1}</Badge>
            </div>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
              <div className="space-y-1">
                <div className="flex items-center gap-2 text-muted-foreground text-sm">
                  <Zap className="w-4 h-4" />
                  <span>XP Total</span>
                </div>
                <p className="text-2xl font-bold">{userData?.xp || 0}</p>
              </div>
              <div className="space-y-1">
                <div className="flex items-center gap-2 text-muted-foreground text-sm">
                  <BookOpen className="w-4 h-4" />
                  <span>Módulos</span>
                </div>
                <p className="text-2xl font-bold">
                  {completedModules}/{totalModules}
                </p>
              </div>
              <div className="space-y-1">
                <div className="flex items-center gap-2 text-muted-foreground text-sm">
                  <Trophy className="w-4 h-4" />
                  <span>Conquistas</span>
                </div>
                <p className="text-2xl font-bold">
                  {userAchievements?.length || 0}/{totalAchievements?.length || 0}
                </p>
              </div>
              <div className="space-y-1">
                <div className="flex items-center gap-2 text-muted-foreground text-sm">
                  <Calendar className="w-4 h-4" />
                  <span>Conclusão</span>
                </div>
                <p className="text-2xl font-bold">{completionPercentage}%</p>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card className="border-2 border-border pixel-shadow">
          <CardHeader>
            <CardTitle>Conquistas Recentes</CardTitle>
            <CardDescription>Suas últimas conquistas desbloqueadas</CardDescription>
          </CardHeader>
          <CardContent>
            {userAchievements && userAchievements.length > 0 ? (
              <div className="space-y-3">
                {userAchievements.slice(0, 5).map((ua: any) => (
                  <div key={ua.id} className="flex items-center justify-between p-3 border-2 border-border rounded">
                    <div className="flex items-center gap-3">
                      <span className="text-2xl">{ua.achievements.icon}</span>
                      <div>
                        <p className="font-bold">{ua.achievements.name}</p>
                        <p className="text-sm text-muted-foreground">{ua.achievements.description}</p>
                      </div>
                    </div>
                    <span className="text-xs text-muted-foreground">
                      {new Date(ua.unlocked_at).toLocaleDateString("pt-BR")}
                    </span>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-center text-muted-foreground py-8">
                Você ainda não desbloqueou nenhuma conquista. Complete módulos para ganhar XP e desbloquear conquistas!
              </p>
            )}
          </CardContent>
        </Card>

        <Card className="border-2 border-border pixel-shadow">
          <CardHeader>
            <CardTitle>Estatísticas de Aprendizado</CardTitle>
            <CardDescription>Seu progresso ao longo do tempo</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="space-y-2">
              <div className="flex justify-between text-sm">
                <span>Progresso nos Módulos</span>
                <span className="font-bold">{completionPercentage}%</span>
              </div>
              <div className="w-full bg-muted rounded-full h-3 border-2 border-border">
                <div
                  className="bg-primary h-full rounded-full transition-all"
                  style={{ width: `${completionPercentage}%` }}
                />
              </div>
            </div>
            <div className="grid grid-cols-2 gap-4 pt-4">
              <div className="p-4 border-2 border-border rounded">
                <p className="text-sm text-muted-foreground">Próximo Nível</p>
                <p className="text-xl font-bold">{(userData?.level || 1) * 100 - (userData?.xp || 0)} XP</p>
              </div>
              <div className="p-4 border-2 border-border rounded">
                <p className="text-sm text-muted-foreground">Membro desde</p>
                <p className="text-xl font-bold">
                  {new Date(userData?.created_at || "").toLocaleDateString("pt-BR", {
                    month: "short",
                    year: "numeric",
                  })}
                </p>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
