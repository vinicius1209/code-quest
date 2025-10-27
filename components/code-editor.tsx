"use client"

import { useState } from "react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { runPythonCode } from "@/lib/pyodide-loader"
import { Play, RotateCcw, CheckCircle2, XCircle } from "lucide-react"
import CodeMirror from "@uiw/react-codemirror"
import { python } from "@codemirror/lang-python"
import { EditorView } from "@codemirror/view"

interface CodeEditorProps {
  initialCode: string
  expectedOutput: string
  onSuccess: () => void
  validationType?: 'exact_match' | 'regex' | 'contains'
  validationPattern?: string | null
  codeMustContain?: string[] | null
  codeMustNotContain?: string[] | null
}

export function CodeEditor({
  initialCode,
  expectedOutput,
  onSuccess,
  validationType = 'exact_match',
  validationPattern,
  codeMustContain,
  codeMustNotContain
}: CodeEditorProps) {
  const [code, setCode] = useState(initialCode)
  const [output, setOutput] = useState("")
  const [error, setError] = useState<string | null>(null)
  const [isRunning, setIsRunning] = useState(false)
  const [isCorrect, setIsCorrect] = useState<boolean | null>(null)

  const validateCode = (code: string): { valid: boolean; error?: string } => {
    // Check if code must contain certain patterns
    if (codeMustContain && codeMustContain.length > 0) {
      for (const pattern of codeMustContain) {
        if (!code.includes(pattern)) {
          return {
            valid: false,
            error: `Seu código deve conter: "${pattern}"`
          }
        }
      }
    }

    // Check if code must NOT contain certain patterns
    if (codeMustNotContain && codeMustNotContain.length > 0) {
      for (const pattern of codeMustNotContain) {
        if (code.includes(pattern)) {
          return {
            valid: false,
            error: `Seu código não deve conter: "${pattern}". Use variáveis!`
          }
        }
      }
    }

    return { valid: true }
  }

  const validateOutput = (output: string): boolean => {
    const trimmedOutput = output.trim()

    switch (validationType) {
      case 'regex':
        if (!validationPattern) return false
        try {
          const regex = new RegExp(validationPattern)
          return regex.test(trimmedOutput)
        } catch (e) {
          console.error('Invalid regex pattern:', validationPattern, e)
          return false
        }

      case 'contains':
        if (!validationPattern) return false
        return trimmedOutput.includes(validationPattern)

      case 'exact_match':
      default:
        return trimmedOutput === expectedOutput.trim()
    }
  }

  const handleRun = async () => {
    setIsRunning(true)
    setError(null)
    setOutput("")
    setIsCorrect(null)

    // Step 1: Validate code structure before running
    const codeValidation = validateCode(code)
    if (!codeValidation.valid) {
      setError(codeValidation.error || 'Código inválido')
      setIsCorrect(false)
      setIsRunning(false)
      return
    }

    // Step 2: Run the code
    const result = await runPythonCode(code)

    if (result.error) {
      setError(result.error)
      setIsCorrect(false)
    } else {
      setOutput(result.output)

      // Step 3: Validate output
      const outputValid = validateOutput(result.output)
      setIsCorrect(outputValid)

      if (outputValid) {
        onSuccess()
      }
    }

    setIsRunning(false)
  }

  const handleReset = () => {
    setCode(initialCode)
    setOutput("")
    setError(null)
    setIsCorrect(null)
  }

  return (
    <div className="space-y-4">
      <Card className="border-2 border-border pixel-shadow">
        <CardHeader>
          <CardTitle className="text-lg">Editor de Código</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="border-2 border-border rounded overflow-hidden">
            <CodeMirror
              value={code}
              height="200px"
              extensions={[
                python(),
                EditorView.lineWrapping,
              ]}
              onChange={(value) => setCode(value)}
              theme="light"
              basicSetup={{
                lineNumbers: true,
                highlightActiveLineGutter: true,
                highlightSpecialChars: true,
                foldGutter: false,
                drawSelection: true,
                dropCursor: true,
                allowMultipleSelections: true,
                indentOnInput: true,
                syntaxHighlighting: true,
                bracketMatching: true,
                closeBrackets: true,
                autocompletion: true,
                rectangularSelection: true,
                crosshairCursor: true,
                highlightActiveLine: true,
                highlightSelectionMatches: true,
                closeBracketsKeymap: true,
                searchKeymap: true,
                foldKeymap: true,
                completionKeymap: true,
                lintKeymap: true,
              }}
              style={{
                fontSize: "14px",
                fontFamily: "'IBM Plex Mono', monospace",
              }}
            />
          </div>

          <div className="flex gap-2">
            <Button
              onClick={handleRun}
              disabled={isRunning}
              className="pixel-shadow hover:translate-y-[-2px] active:translate-y-[2px] transition-transform"
            >
              <Play className="w-4 h-4 mr-2" />
              {isRunning ? "Executando..." : "Executar"}
            </Button>
            <Button
              onClick={handleReset}
              variant="outline"
              className="pixel-shadow hover:translate-y-[-2px] active:translate-y-[2px] transition-transform bg-transparent"
            >
              <RotateCcw className="w-4 h-4 mr-2" />
              Resetar
            </Button>
          </div>
        </CardContent>
      </Card>

      {(output || error || isCorrect !== null) && (
        <Card className="border-2 border-border pixel-shadow">
          <CardHeader>
            <CardTitle className="text-lg flex items-center gap-2">
              Resultado
              {isCorrect === true && <CheckCircle2 className="w-5 h-5 text-green-600" />}
              {isCorrect === false && <XCircle className="w-5 h-5 text-destructive" />}
            </CardTitle>
          </CardHeader>
          <CardContent>
            {error ? (
              <div className="bg-destructive/10 border-2 border-destructive p-4 rounded">
                <p className="text-sm text-destructive font-mono">{error}</p>
              </div>
            ) : (
              <div
                className={`border-2 p-4 rounded ${
                  isCorrect ? "bg-green-50 border-green-600" : "bg-card border-border"
                }`}
              >
                <p className="text-sm font-mono whitespace-pre-wrap">{output}</p>
              </div>
            )}

            {isCorrect === true && (
              <div className="mt-4 p-4 bg-green-50 border-2 border-green-600 rounded">
                <p className="text-sm font-bold text-green-700">Parabéns! Você acertou!</p>
              </div>
            )}

            {isCorrect === false && !error && (
              <div className="mt-4 p-4 bg-yellow-50 border-2 border-yellow-600 rounded">
                <p className="text-sm font-bold text-yellow-700">Não foi dessa vez. Tente novamente!</p>
                <p className="text-xs text-yellow-600 mt-1">Esperado: {expectedOutput}</p>
              </div>
            )}
          </CardContent>
        </Card>
      )}
    </div>
  )
}
