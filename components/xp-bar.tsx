"use client"

import { Progress } from "@/components/ui/progress"
import { Card, CardContent } from "@/components/ui/card"

interface XpBarProps {
  currentXp: number
  level: number
}

export function XpBar({ currentXp, level }: XpBarProps) {
  const xpForCurrentLevel = (level - 1) * 100
  const xpForNextLevel = level * 100
  const xpInCurrentLevel = currentXp - xpForCurrentLevel
  const xpNeededForLevel = xpForNextLevel - xpForCurrentLevel
  const progress = (xpInCurrentLevel / xpNeededForLevel) * 100

  return (
    <Card className="border-2 border-border pixel-shadow">
      <CardContent className="pt-6">
        <div className="space-y-2">
          <div className="flex items-center justify-between text-sm">
            <span className="font-bold">Nível {level}</span>
            <span className="text-muted-foreground">
              {xpInCurrentLevel} / {xpNeededForLevel} XP
            </span>
          </div>
          <Progress value={progress} className="h-3 border-2 border-border" />
          <p className="text-xs text-muted-foreground text-center">
            {xpNeededForLevel - xpInCurrentLevel} XP para o próximo nível
          </p>
        </div>
      </CardContent>
    </Card>
  )
}
