"use client"

let pyodideInstance: any = null
let pyodideLoading: Promise<any> | null = null

export async function loadPyodide() {
  if (pyodideInstance) {
    return pyodideInstance
  }

  if (pyodideLoading) {
    return pyodideLoading
  }

  pyodideLoading = (async () => {
    // @ts-ignore
    const pyodide = await window.loadPyodide({
      indexURL: "https://cdn.jsdelivr.net/pyodide/v0.24.1/full/",
    })
    pyodideInstance = pyodide
    return pyodide
  })()

  return pyodideLoading
}

export async function runPythonCode(code: string): Promise<{ output: string; error: string | null }> {
  try {
    const pyodide = await loadPyodide()

    // Capture stdout using a more reliable method
    let output = ""

    // Create a custom stdout handler
    await pyodide.runPythonAsync(`
import sys
from io import StringIO
sys.stdout = StringIO()
`)

    // Run the user's code
    await pyodide.runPythonAsync(code)

    // Get the captured output
    output = await pyodide.runPythonAsync(`
sys.stdout.getvalue()
`)

    return { output: output.trim(), error: null }
  } catch (error: any) {
    return { output: "", error: error.message || "Erro ao executar o código" }
  }
}
