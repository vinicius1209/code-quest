import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Lock } from "lucide-react"

interface AchievementCardProps {
  name: string
  description: string
  icon: string
  xpRequired: number
  isUnlocked: boolean
  unlockedAt?: string
}

export function AchievementCard({ name, description, icon, xpRequired, isUnlocked, unlockedAt }: AchievementCardProps) {
  return (
    <Card className={`border-2 border-border pixel-shadow ${!isUnlocked ? "opacity-50" : ""}`}>
      <CardHeader>
        <div className="flex items-start justify-between">
          <div className="flex items-center gap-3">
            <div className="text-3xl">{isUnlocked ? icon : <Lock className="w-8 h-8 text-muted-foreground" />}</div>
            <div>
              <CardTitle className="text-lg">{name}</CardTitle>
              <CardDescription>{description}</CardDescription>
            </div>
          </div>
        </div>
      </CardHeader>
      <CardContent>
        <div className="flex items-center justify-between">
          <Badge variant={isUnlocked ? "default" : "secondary"} className="pixel-shadow-sm">
            {xpRequired} XP
          </Badge>
          {isUnlocked && unlockedAt && (
            <span className="text-xs text-muted-foreground">
              Desbloqueado em {new Date(unlockedAt).toLocaleDateString("pt-BR")}
            </span>
          )}
        </div>
      </CardContent>
    </Card>
  )
}
