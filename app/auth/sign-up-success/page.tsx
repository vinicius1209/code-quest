import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"

export default function SignUpSuccessPage() {
  return (
    <div className="flex min-h-screen w-full items-center justify-center p-6 bg-background">
      <div className="w-full max-w-sm">
        <Card className="border-2 border-border pixel-shadow">
          <CardHeader>
            <CardTitle className="text-2xl">Obrigado por se cadastrar!</CardTitle>
            <CardDescription>Verifique seu email para confirmar</CardDescription>
          </CardHeader>
          <CardContent>
            <p className="text-sm text-muted-foreground">
              Você se cadastrou com sucesso. Por favor, verifique seu email para confirmar sua conta antes de fazer
              login.
            </p>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
