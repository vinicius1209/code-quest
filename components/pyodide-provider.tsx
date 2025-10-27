"use client"

import { useEffect, useState } from "react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Loader2 } from "lucide-react"

interface PyodideProviderProps {
  children: React.ReactNode
}

export function PyodideProvider({ children }: PyodideProviderProps) {
  const [isPyodideLoaded, setIsPyodideLoaded] = useState(false)
  const [loadError, setLoadError] = useState<string | null>(null)

  useEffect(() => {
    // Check if Pyodide script is already loaded
    if (typeof window !== "undefined" && (window as any).loadPyodide) {
      setIsPyodideLoaded(true)
      return
    }

    // Load Pyodide script
    const script = document.createElement("script")
    script.src = "https://cdn.jsdelivr.net/pyodide/v0.24.1/full/pyodide.js"
    script.async = true

    script.onload = () => {
      setIsPyodideLoaded(true)
    }

    script.onerror = () => {
      setLoadError("Erro ao carregar o ambiente Python. Verifique sua conexão com a internet.")
    }

    document.body.appendChild(script)

    return () => {
      // Only remove if we added it
      if (document.body.contains(script)) {
        document.body.removeChild(script)
      }
    }
  }, [])

  if (loadError) {
    return (
      <Card className="border-2 border-destructive pixel-shadow">
        <CardHeader>
          <CardTitle className="text-destructive">Erro ao Carregar</CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-sm text-muted-foreground">{loadError}</p>
        </CardContent>
      </Card>
    )
  }

  if (!isPyodideLoaded) {
    return (
      <Card className="border-2 border-border pixel-shadow">
        <CardHeader>
          <CardTitle>Carregando Ambiente Python...</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="flex items-center justify-center py-8 gap-3">
            <Loader2 className="animate-spin h-8 w-8 text-primary" />
            <p className="text-sm text-muted-foreground">
              Preparando o editor de código...
            </p>
          </div>
        </CardContent>
      </Card>
    )
  }

  return <>{children}</>
}
