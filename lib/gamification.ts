import { createClient } from "@/lib/supabase/server"

export async function checkAndUnlockAchievements(userId: string) {
  const supabase = await createClient()

  // Get user data
  const { data: user } = await supabase.from("users").select("xp").eq("id", userId).single()

  if (!user) return

  // Get all achievements
  const { data: achievements } = await supabase.from("achievements").select("*")

  // Get user's unlocked achievements
  const { data: unlockedAchievements } = await supabase
    .from("user_achievements")
    .select("achievement_id")
    .eq("user_id", userId)

  const unlockedIds = new Set(unlockedAchievements?.map((ua) => ua.achievement_id) || [])

  // Check which achievements should be unlocked
  const toUnlock = achievements?.filter((achievement) => {
    return !unlockedIds.has(achievement.id) && user.xp >= achievement.xp_required
  })

  // Unlock new achievements
  if (toUnlock && toUnlock.length > 0) {
    const newAchievements = toUnlock.map((achievement) => ({
      user_id: userId,
      achievement_id: achievement.id,
    }))

    await supabase.from("user_achievements").insert(newAchievements)
  }

  return toUnlock
}
