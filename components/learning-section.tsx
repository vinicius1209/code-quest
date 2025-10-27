"use client"

import { useState } from "react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs"
import { BookOpen, Code, Lightbulb, ListChecks } from "lucide-react"
import { Badge } from "@/components/ui/badge"

interface LearningContent {
  theory: string
  examples: string[]
  tips: string[]
  keyPoints: string[]
}

interface LearningSectionProps {
  content: LearningContent
}

export function LearningSection({ content }: LearningSectionProps) {
  const [activeTab, setActiveTab] = useState("theory")

  return (
    <Card className="border-2 border-border pixel-shadow bg-accent/30">
      <CardHeader>
        <CardTitle className="flex items-center gap-2 text-xl">
          <BookOpen className="w-6 h-6" />
          Material de Estudo
        </CardTitle>
      </CardHeader>
      <CardContent>
        <Tabs value={activeTab} onValueChange={setActiveTab} className="w-full">
          <TabsList className="grid w-full grid-cols-4 border-2 border-border pixel-shadow-sm">
            <TabsTrigger
              value="theory"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground data-[state=active]:pixel-shadow-sm"
            >
              <BookOpen className="w-4 h-4 mr-2" />
              <span className="hidden sm:inline">Teoria</span>
            </TabsTrigger>
            <TabsTrigger
              value="examples"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground data-[state=active]:pixel-shadow-sm"
            >
              <Code className="w-4 h-4 mr-2" />
              <span className="hidden sm:inline">Exemplos</span>
            </TabsTrigger>
            <TabsTrigger
              value="tips"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground data-[state=active]:pixel-shadow-sm"
            >
              <Lightbulb className="w-4 h-4 mr-2" />
              <span className="hidden sm:inline">Dicas</span>
            </TabsTrigger>
            <TabsTrigger
              value="keypoints"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground data-[state=active]:pixel-shadow-sm"
            >
              <ListChecks className="w-4 h-4 mr-2" />
              <span className="hidden sm:inline">Resumo</span>
            </TabsTrigger>
          </TabsList>

          <TabsContent value="theory" className="mt-4 space-y-4">
            <Card className="border-2 border-border pixel-shadow-sm bg-card">
              <CardContent className="pt-6">
                <div className="prose prose-sm max-w-none">
                  <p className="text-sm leading-relaxed whitespace-pre-line">{content.theory}</p>
                </div>
              </CardContent>
            </Card>
          </TabsContent>

          <TabsContent value="examples" className="mt-4 space-y-4">
            {content.examples.map((example, index) => (
              <Card key={index} className="border-2 border-border pixel-shadow-sm bg-card">
                <CardHeader>
                  <div className="flex items-center gap-2">
                    <Badge variant="secondary" className="pixel-shadow-sm">
                      Exemplo {index + 1}
                    </Badge>
                  </div>
                </CardHeader>
                <CardContent>
                  <pre className="bg-muted p-4 rounded border-2 border-border overflow-x-auto">
                    <code className="text-sm font-mono">{example}</code>
                  </pre>
                </CardContent>
              </Card>
            ))}
          </TabsContent>

          <TabsContent value="tips" className="mt-4 space-y-3">
            {content.tips.map((tip, index) => (
              <Card
                key={index}
                className="border-2 border-border pixel-shadow-sm bg-[#FFFBEA] hover:bg-accent/50 transition-colors"
              >
                <CardContent className="pt-6">
                  <div className="flex items-start gap-3">
                    <Lightbulb className="w-5 h-5 mt-0.5 flex-shrink-0 text-[#F6A609]" />
                    <p className="text-sm leading-relaxed">{tip}</p>
                  </div>
                </CardContent>
              </Card>
            ))}
          </TabsContent>

          <TabsContent value="keypoints" className="mt-4 space-y-3">
            <Card className="border-2 border-border pixel-shadow-sm bg-card">
              <CardContent className="pt-6">
                <ul className="space-y-3">
                  {content.keyPoints.map((point, index) => (
                    <li key={index} className="flex items-start gap-3">
                      <span className="flex-shrink-0 w-6 h-6 rounded-full bg-primary border-2 border-border flex items-center justify-center text-xs font-bold">
                        {index + 1}
                      </span>
                      <p className="text-sm leading-relaxed pt-0.5">{point}</p>
                    </li>
                  ))}
                </ul>
              </CardContent>
            </Card>
          </TabsContent>
        </Tabs>
      </CardContent>
    </Card>
  )
}
