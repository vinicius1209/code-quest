import { redirect } from "next/navigation"
import { createClient } from "@/lib/supabase/server"
import { Navbar } from "@/components/navbar"
import { AchievementCard } from "@/components/achievement-card"
import type { Achievement, UserAchievement } from "@/lib/types"

export default async function AchievementsPage() {
  const supabase = await createClient()

  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user) {
    redirect("/auth/login")
  }

  // Fetch user data
  const { data: userData } = await supabase.from("users").select("xp").eq("id", user.id).single()

  // Fetch all achievements
  const { data: achievements } = await supabase
    .from("achievements")
    .select("*")
    .order("xp_required", { ascending: true })

  // Fetch user's unlocked achievements
  const { data: userAchievements } = await supabase.from("user_achievements").select("*").eq("user_id", user.id)

  const unlockedMap = new Map(userAchievements?.map((ua: UserAchievement) => [ua.achievement_id, ua]) || [])

  const achievementsWithStatus = achievements?.map((achievement: Achievement) => {
    const unlocked = unlockedMap.get(achievement.id)
    return {
      ...achievement,
      isUnlocked: !!unlocked || (userData?.xp || 0) >= achievement.xp_required,
      unlockedAt: unlocked?.unlocked_at,
    }
  })

  const unlockedCount = achievementsWithStatus?.filter((a) => a.isUnlocked).length || 0
  const totalCount = achievements?.length || 0

  return (
    <div className="min-h-screen bg-background">
      <Navbar />
      <div className="max-w-4xl mx-auto p-6 space-y-6">
        <div className="space-y-2">
          <h1 className="text-3xl font-bold">Conquistas</h1>
          <p className="text-muted-foreground">
            Você desbloqueou {unlockedCount} de {totalCount} conquistas
          </p>
        </div>

        <div className="grid gap-4 md:grid-cols-2">
          {achievementsWithStatus?.map((achievement) => (
            <AchievementCard
              key={achievement.id}
              name={achievement.name}
              description={achievement.description}
              icon={achievement.icon}
              xpRequired={achievement.xp_required}
              isUnlocked={achievement.isUnlocked}
              unlockedAt={achievement.unlockedAt}
            />
          ))}
        </div>
      </div>
    </div>
  )
}
