"use client"

import { useEffect, useState } from "react"
import { createClient } from "@/lib/supabase/client"
import { useRouter } from "next/navigation"

interface UserData {
  username: string
  xp: number
  level: number
}

export function UserAvatar() {
  const [userData, setUserData] = useState<UserData | null>(null)
  const [isLoading, setIsLoading] = useState(true)
  const router = useRouter()

  useEffect(() => {
    const fetchUserData = async () => {
      const supabase = createClient()
      const {
        data: { user },
      } = await supabase.auth.getUser()

      if (user) {
        const { data } = await supabase.from("users").select("username, xp, level").eq("id", user.id).single()

        if (data) {
          setUserData(data)
        }
      }

      setIsLoading(false)
    }

    fetchUserData()

    // Subscribe to refresh
    const interval = setInterval(fetchUserData, 3000)
    return () => clearInterval(interval)
  }, [])

  if (isLoading) {
    return (
      <div
        className="flex items-center gap-2 border-2 border-border bg-white px-[10px] py-[6px]"
        style={{ borderRadius: "2px", boxShadow: "2px 2px 0px #000000" }}
      >
        <div className="w-8 h-8 border-2 border-border bg-[#E6E2D3] animate-pulse" />
        <div className="space-y-1">
          <div className="w-20 h-3 bg-[#E6E2D3] animate-pulse" />
          <div className="w-16 h-2 bg-[#E6E2D3] animate-pulse" />
        </div>
      </div>
    )
  }

  if (!userData) {
    return null
  }

  const xpProgress = userData.xp % 100
  const progressPercentage = (xpProgress / 100) * 100

  return (
    <div
      className="flex items-center gap-2 border-2 border-black bg-white cursor-pointer hover:bg-[#FAF7F0] transition-colors"
      style={{
        padding: "6px 10px",
        borderRadius: "2px",
        boxShadow: "2px 2px 0px #000000",
      }}
      onClick={() => router.push("/profile")}
    >
      {/* Avatar Square with Level */}
      <div
        className="flex items-center justify-center border-2 border-black bg-[#FFD84D] font-bold text-black"
        style={{
          width: "32px",
          height: "32px",
          fontFamily: "'IBM Plex Mono', monospace",
          fontSize: "14px",
        }}
      >
        {userData.level}
      </div>

      {/* Username */}
      <span
        className="font-bold text-black"
        style={{
          fontFamily: "'IBM Plex Mono', monospace",
          fontSize: "14px",
        }}
      >
        {userData.username}
      </span>

      {/* XP Bar */}
      <div
        className="border-2 border-black bg-[#FAF7F0] relative overflow-hidden"
        style={{
          width: "100px",
          height: "8px",
        }}
      >
        <div
          className="bg-[#FFD84D] h-full transition-all duration-300"
          style={{
            width: `${progressPercentage}%`,
            boxShadow: "inset 1px 1px 0px #000000",
          }}
        />
      </div>

      {/* XP Label */}
      <span
        className="text-[#2B2B2B] font-bold"
        style={{
          fontSize: "10px",
          fontFamily: "'IBM Plex Mono', monospace",
        }}
      >
        {xpProgress}/100
      </span>
    </div>
  )
}
