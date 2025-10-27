"use client"

import Link from "next/link"
import { usePathname } from "next/navigation"
import { Button } from "@/components/ui/button"
import { UserAvatar } from "@/components/user-avatar"
import { createClient } from "@/lib/supabase/client"
import { useRouter } from "next/navigation"
import { Home, BookOpen, Trophy, User, LogOut } from "lucide-react"

export function Navbar() {
  const pathname = usePathname()
  const router = useRouter()

  const handleLogout = async () => {
    const supabase = createClient()
    await supabase.auth.signOut()
    router.push("/")
  }

  const navItems = [
    { href: "/dashboard", label: "Dashboard", icon: Home },
    { href: "/modules", label: "Módulos", icon: BookOpen },
    { href: "/achievements", label: "Conquistas", icon: Trophy },
    { href: "/profile", label: "Perfil", icon: User },
  ]

  return (
    <nav className="border-b-2 border-border bg-secondary">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between h-16">
          <div className="flex items-center gap-8">
            <Link href="/dashboard" className="font-bold text-xl">
              CodeQuest
            </Link>
            <div className="hidden md:flex items-center gap-2">
              {navItems.map((item) => {
                const Icon = item.icon
                const isActive = pathname === item.href
                return (
                  <Button
                    key={item.href}
                    asChild
                    variant={isActive ? "default" : "ghost"}
                    size="sm"
                    className={isActive ? "pixel-shadow" : ""}
                  >
                    <Link href={item.href}>
                      <Icon className="w-4 h-4 mr-2" />
                      {item.label}
                    </Link>
                  </Button>
                )
              })}
            </div>
          </div>
          <div className="flex items-center gap-3">
            <UserAvatar />
            <Button
              onClick={handleLogout}
              variant="outline"
              size="sm"
              className="pixel-shadow bg-transparent hover:bg-destructive hover:text-white"
            >
              <LogOut className="w-4 h-4 md:mr-2" />
              <span className="hidden md:inline">Sair</span>
            </Button>
          </div>
        </div>
      </div>
    </nav>
  )
}
