"use client"

import { useState } from "react"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { CodeEditor } from "@/components/code-editor"
import {
  Collapsible,
  CollapsibleContent,
  CollapsibleTrigger,
} from "@/components/ui/collapsible"
import { ChevronDown, ChevronUp, Lock, CheckCircle2, Star, Lightbulb } from "lucide-react"
import type { ModuleExercise } from "@/lib/types"

interface ExerciseCardProps {
  exercise: ModuleExercise
  isLocked: boolean
  isCompleted: boolean
  onSuccess: (exerciseId: string) => void
}

export function ExerciseCard({ exercise, isLocked, isCompleted, onSuccess }: ExerciseCardProps) {
  const [isOpen, setIsOpen] = useState(!isLocked && !isCompleted)
  const [showHints, setShowHints] = useState(false)

  const getDifficultyColor = (level: number) => {
    switch (level) {
      case 1:
        return "bg-[#3FD07A] text-white"
      case 2:
        return "bg-[#F6A609] text-white"
      case 3:
        return "bg-[#E63946] text-white"
      default:
        return "bg-muted"
    }
  }

  const getDifficultyLabel = (level: number) => {
    switch (level) {
      case 1:
        return "Fácil"
      case 2:
        return "Médio"
      case 3:
        return "Difícil"
      default:
        return "Normal"
    }
  }

  return (
    <Collapsible open={isOpen} onOpenChange={setIsOpen}>
      <Card
        className={`border-2 pixel-shadow transition-all ${
          isLocked
            ? "bg-muted/30 border-muted"
            : isCompleted
              ? "bg-green-50 border-green-600"
              : "border-border bg-card"
        }`}
      >
        <CollapsibleTrigger asChild>
          <CardHeader className="cursor-pointer hover:bg-accent/10 transition-colors">
            <div className="flex items-start justify-between gap-4">
              <div className="flex-1 space-y-2">
                <div className="flex items-center gap-2 flex-wrap">
                  <CardTitle className="text-lg flex items-center gap-2">
                    {isLocked && <Lock className="w-4 h-4 text-muted-foreground" />}
                    {isCompleted && <CheckCircle2 className="w-5 h-5 text-green-600" />}
                    {exercise.title}
                  </CardTitle>
                  <Badge className={`${getDifficultyColor(exercise.difficulty_level)} pixel-shadow-sm`}>
                    {getDifficultyLabel(exercise.difficulty_level)}
                  </Badge>
                  <Badge variant="secondary" className="pixel-shadow-sm">
                    <Star className="w-3 h-3 mr-1" />
                    +{exercise.xp_reward} XP
                  </Badge>
                </div>
                <CardDescription className={isLocked ? "text-muted-foreground" : ""}>
                  {exercise.description}
                </CardDescription>
              </div>
              <Button
                variant="ghost"
                size="sm"
                className="flex-shrink-0"
                disabled={isLocked}
              >
                {isOpen ? <ChevronUp className="w-5 h-5" /> : <ChevronDown className="w-5 h-5" />}
              </Button>
            </div>
          </CardHeader>
        </CollapsibleTrigger>

        {!isLocked && (
          <CollapsibleContent>
            <CardContent className="space-y-4 pt-0">
              {/* Hints Section */}
              {exercise.hints && exercise.hints.length > 0 && (
                <div className="space-y-2">
                  <Button
                    variant="outline"
                    size="sm"
                    onClick={() => setShowHints(!showHints)}
                    className="pixel-shadow-sm bg-transparent"
                  >
                    <Lightbulb className="w-4 h-4 mr-2" />
                    {showHints ? "Ocultar Dicas" : "Ver Dicas"}
                  </Button>
                  {showHints && (
                    <div className="space-y-2">
                      {exercise.hints.map((hint, index) => (
                        <Card
                          key={index}
                          className="border-2 border-[#F6A609] bg-[#FFFBEA] pixel-shadow-sm"
                        >
                          <CardContent className="pt-4 pb-4">
                            <div className="flex items-start gap-2">
                              <Lightbulb className="w-4 h-4 mt-0.5 flex-shrink-0 text-[#F6A609]" />
                              <p className="text-sm">{hint}</p>
                            </div>
                          </CardContent>
                        </Card>
                      ))}
                    </div>
                  )}
                </div>
              )}

              {/* Code Editor */}
              <CodeEditor
                initialCode={exercise.code_template}
                expectedOutput={exercise.expected_output}
                onSuccess={() => onSuccess(exercise.id)}
                validationType={exercise.validation_type}
                validationPattern={exercise.validation_pattern}
                codeMustContain={exercise.code_must_contain}
                codeMustNotContain={exercise.code_must_not_contain}
              />

              {isCompleted && (
                <Card className="border-2 border-green-600 bg-green-50 pixel-shadow-sm">
                  <CardContent className="pt-4 pb-4">
                    <p className="text-center text-sm font-bold text-green-700">
                      ✓ Exercício completo! Você ganhou {exercise.xp_reward} XP!
                    </p>
                  </CardContent>
                </Card>
              )}
            </CardContent>
          </CollapsibleContent>
        )}

        {isLocked && (
          <CardContent className="pt-0">
            <div className="flex items-center gap-2 text-sm text-muted-foreground">
              <Lock className="w-4 h-4" />
              <span>Complete o exercício anterior para desbloquear</span>
            </div>
          </CardContent>
        )}
      </Card>
    </Collapsible>
  )
}
