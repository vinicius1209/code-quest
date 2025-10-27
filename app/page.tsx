import Link from "next/link"
import { Button } from "@/components/ui/button"

export default function Home() {
  return (
    <div className="min-h-screen flex flex-col items-center justify-center p-6 bg-background">
      <div className="max-w-2xl w-full text-center space-y-8">
        <div className="space-y-4">
          <h1 className="text-4xl font-bold tracking-tight">CodeQuest</h1>
          <p className="text-xl text-muted-foreground">Aprenda programação de forma divertida e gamificada</p>
        </div>

        <div className="flex flex-col sm:flex-row gap-4 justify-center">
          <Button
            asChild
            size="lg"
            className="pixel-shadow hover:translate-y-[-2px] active:translate-y-[2px] transition-transform"
          >
            <Link href="/auth/sign-up">Começar Agora</Link>
          </Button>
          <Button
            asChild
            variant="outline"
            size="lg"
            className="pixel-shadow hover:translate-y-[-2px] active:translate-y-[2px] transition-transform bg-transparent"
          >
            <Link href="/auth/login">Já tenho conta</Link>
          </Button>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mt-12">
          <div className="border-2 border-border bg-card p-6 pixel-shadow">
            <div className="text-2xl mb-2">🎮</div>
            <h3 className="font-bold mb-2">Gamificado</h3>
            <p className="text-sm text-muted-foreground">Ganhe XP, suba de nível e desbloqueie conquistas</p>
          </div>
          <div className="border-2 border-border bg-card p-6 pixel-shadow">
            <div className="text-2xl mb-2">🐍</div>
            <h3 className="font-bold mb-2">Python Interativo</h3>
            <p className="text-sm text-muted-foreground">Execute código direto no navegador</p>
          </div>
          <div className="border-2 border-border bg-card p-6 pixel-shadow">
            <div className="text-2xl mb-2">📚</div>
            <h3 className="font-bold mb-2">Progressivo</h3>
            <p className="text-sm text-muted-foreground">Módulos que evoluem com você</p>
          </div>
        </div>
      </div>
    </div>
  )
}
