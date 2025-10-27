-- Add Functions and Methods module (Module 6)
insert into public.modules (title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, learning_content) values
(
  'Funções e Métodos',
  'Aprenda a criar e usar funções para organizar e reutilizar código',
  3,
  200,
  '# Crie uma função que retorna a soma de dois números
def somar(a, b):
    return ___

# Teste a função
resultado = somar(5, 3)
print(resultado)',
  '8',
  6,
  '{
    "theory": "Funções são blocos de código reutilizáveis que executam uma tarefa específica. Elas ajudam a organizar o código, evitar repetição e tornar o programa mais fácil de entender e manter.\n\nEm Python, definimos funções usando a palavra-chave def, seguida do nome da função e parênteses. As funções podem receber parâmetros (dados de entrada) e retornar valores usando return.",
    "examples": [
      "# Função simples sem parâmetros\ndef saudar():\n    print(\"Olá!\")\n\nsaudar()\n# Saída: Olá!",
      "# Função com parâmetros\ndef somar(a, b):\n    return a + b\n\nresultado = somar(5, 3)\nprint(resultado)\n# Saída: 8",
      "# Função com múltiplos retornos\ndef operacoes(x, y):\n    soma = x + y\n    produto = x * y\n    return soma, produto\n\ns, p = operacoes(4, 3)\nprint(s)  # 7\nprint(p)  # 12"
    ],
    "tips": [
      "Use nomes descritivos para suas funções que indiquem o que elas fazem (ex: calcular_media, verificar_par).",
      "Funções devem fazer apenas uma coisa e fazer bem feito - isso se chama princípio da responsabilidade única.",
      "Use return para devolver valores da função. Sem return, a função retorna None.",
      "Parâmetros são como variáveis locais - só existem dentro da função.",
      "Você pode chamar uma função quantas vezes quiser depois de defini-la.",
      "Indentação é crucial! O código dentro da função deve estar indentado."
    ],
    "keyPoints": [
      "Funções são definidas com def nome_funcao(parametros):",
      "Use return para devolver valores da função",
      "Parâmetros permitem passar dados para a função",
      "Funções promovem reuso de código e organização",
      "Uma função pode chamar outras funções",
      "Funções executam apenas quando são chamadas"
    ]
  }'::jsonb
);
