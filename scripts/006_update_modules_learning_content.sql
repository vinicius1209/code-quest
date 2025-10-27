-- Update learning content for existing modules

-- Module 1: Olá, Mundo!
update public.modules
set learning_content = '{
  "theory": "O comando print() é a forma mais básica de exibir informações na tela em Python. Ele recebe como parâmetro o texto que você deseja mostrar, que deve estar entre aspas.\n\nEm programação, começamos sempre com o famoso \"Olá, Mundo!\" - uma tradição que existe desde os anos 1970! É a maneira mais simples de verificar se tudo está funcionando corretamente.",
  "examples": [
    "# Exemplo básico\nprint(\"Olá, Mundo!\")\n# Saída: Olá, Mundo!",
    "# Você pode imprimir diferentes mensagens\nprint(\"Bem-vindo ao Python!\")\nprint(\"Meu primeiro programa\")\n# Saída:\n# Bem-vindo ao Python!\n# Meu primeiro programa",
    "# Pode usar aspas simples ou duplas\nprint(''Olá com aspas simples'')\nprint(\"Olá com aspas duplas\")\n# Ambos funcionam da mesma forma!"
  ],
  "tips": [
    "As aspas são obrigatórias! Sem elas, Python não entenderá que é um texto.",
    "Você pode usar aspas simples ('' '') ou duplas (\" \"), mas precisa ser consistente em cada texto.",
    "Cada print() cria uma nova linha automaticamente.",
    "Letras maiúsculas e minúsculas fazem diferença em Python - print funciona, mas Print não!"
  ],
  "keyPoints": [
    "print() é usado para exibir informações na tela",
    "O texto deve estar entre aspas (simples ou duplas)",
    "É case-sensitive: print() funciona, Print() não",
    "Cada print() adiciona uma nova linha automaticamente"
  ]
}'::jsonb
where title = 'Olá, Mundo!';

-- Module 2: Variáveis e Números
update public.modules
set learning_content = '{
  "theory": "Variáveis são como caixas que armazenam informações na memória do computador. Você dá um nome para a caixa e coloca um valor dentro dela.\n\nEm Python, criar uma variável é muito simples: basta escolher um nome e usar o sinal de igual (=) para atribuir um valor. O nome da variável deve ser descritivo e seguir algumas regras simples.",
  "examples": [
    "# Criando variáveis com números\nidade = 25\naltura = 1.75\nprint(idade)\nprint(altura)\n# Saída:\n# 25\n# 1.75",
    "# Fazendo operações matemáticas\nx = 10\ny = 5\nsoma = x + y\nprint(soma)\n# Saída: 15",
    "# Variáveis podem ser atualizadas\npontos = 0\npontos = pontos + 10\nprint(pontos)\n# Saída: 10"
  ],
  "tips": [
    "Nomes de variáveis devem começar com letra ou underscore (_), nunca com número.",
    "Use nomes descritivos: ''idade'' é melhor que ''i'' ou ''x''.",
    "Python diferencia maiúsculas de minúsculas: ''idade'' e ''Idade'' são variáveis diferentes.",
    "Evite usar acentos e caracteres especiais em nomes de variáveis.",
    "O sinal = é usado para atribuir valores, não para comparar (isso é feito com ==)."
  ],
  "keyPoints": [
    "Variáveis armazenam dados na memória",
    "Use = para atribuir valores às variáveis",
    "Nomes devem ser descritivos e começar com letra",
    "Python suporta números inteiros e decimais (float)",
    "Você pode fazer operações matemáticas com variáveis"
  ]
}'::jsonb
where title = 'Variáveis e Números';

-- Module 3: Condições: if e else
update public.modules
set learning_content = '{
  "theory": "Estruturas condicionais permitem que seu programa tome decisões. O if verifica se uma condição é verdadeira e executa um bloco de código apenas se for.\n\nO else é opcional e executa um código alternativo quando a condição do if é falsa. A indentação (espaços no início da linha) é CRUCIAL em Python - é assim que ele sabe qual código pertence ao if.",
  "examples": [
    "# Exemplo básico de if\nnumero = 10\nif numero > 0:\n    print(\"Positivo\")\n# Saída: Positivo",
    "# if com else\nidade = 15\nif idade >= 18:\n    print(\"Maior de idade\")\nelse:\n    print(\"Menor de idade\")\n# Saída: Menor de idade",
    "# Comparando valores\nsenha = \"1234\"\nif senha == \"1234\":\n    print(\"Acesso permitido\")\nelse:\n    print(\"Senha incorreta\")\n# Saída: Acesso permitido"
  ],
  "tips": [
    "Não esqueça os dois pontos (:) após a condição do if e do else!",
    "A indentação (normalmente 4 espaços) é obrigatória e define o bloco de código.",
    "Operadores de comparação: == (igual), != (diferente), > (maior), < (menor), >= (maior ou igual), <= (menor ou igual).",
    "Use elif quando precisar verificar múltiplas condições em sequência.",
    "Condições podem ser combinadas com and (e) e or (ou)."
  ],
  "keyPoints": [
    "if executa código apenas se a condição for verdadeira",
    "else executa código quando a condição é falsa",
    "Dois pontos (:) são obrigatórios após if e else",
    "Indentação define qual código pertence a cada bloco",
    "Use operadores de comparação para criar condições"
  ]
}'::jsonb
where title = 'Condições: if e else';

-- Module 4: Loops: for
update public.modules
set learning_content = '{
  "theory": "Loops (laços) permitem repetir ações múltiplas vezes sem escrever o mesmo código repetidamente. O loop for em Python é usado para iterar sobre uma sequência de valores.\n\nA função range() gera uma sequência de números e é muito usada com for. range(1, 6) gera os números de 1 até 5 (o último número não é incluído!).",
  "examples": [
    "# Loop básico com range\nfor i in range(1, 4):\n    print(i)\n# Saída:\n# 1\n# 2\n# 3",
    "# Contando de 1 a 5\nfor numero in range(1, 6):\n    print(numero)\n# Saída: 1, 2, 3, 4, 5",
    "# Loop com operações\nfor i in range(1, 4):\n    resultado = i * 2\n    print(resultado)\n# Saída:\n# 2\n# 4\n# 6"
  ],
  "tips": [
    "range(5) gera números de 0 a 4 (5 números começando do zero).",
    "range(1, 6) gera números de 1 a 5 (o último não é incluído!).",
    "range(0, 10, 2) gera números de 0 a 9, pulando de 2 em 2: 0, 2, 4, 6, 8.",
    "A variável do loop (geralmente i ou num) muda automaticamente a cada iteração.",
    "Não esqueça os dois pontos (:) e a indentação do código dentro do loop!"
  ],
  "keyPoints": [
    "for repete um bloco de código várias vezes",
    "range() gera uma sequência de números",
    "range(início, fim) não inclui o número final",
    "A variável do loop assume cada valor da sequência",
    "Indentação define o código que será repetido"
  ]
}'::jsonb
where title = 'Loops: for';

-- Module 5: Listas
update public.modules
set learning_content = '{
  "theory": "Listas são estruturas que armazenam múltiplos valores em uma única variável. Imagine uma lista como uma caixa com vários compartimentos numerados.\n\nEm Python, listas são criadas usando colchetes [ ] e os itens são separados por vírgulas. Cada item tem uma posição (índice) começando do zero. Então o primeiro item está na posição 0, o segundo na posição 1, e assim por diante.",
  "examples": [
    "# Criando uma lista\nnumeros = [10, 20, 30]\nprint(numeros)\n# Saída: [10, 20, 30]",
    "# Acessando elementos por índice\nfrutas = [\"maçã\", \"banana\", \"laranja\"]\nprint(frutas[0])  # Primeiro item\nprint(frutas[1])  # Segundo item\n# Saída:\n# maçã\n# banana",
    "# Lista com diferentes tipos\nmisturada = [10, \"texto\", 3.14, True]\nprint(misturada[2])\n# Saída: 3.14"
  ],
  "tips": [
    "Índices começam do 0, não do 1! O primeiro elemento é [0].",
    "Use índices negativos para acessar do fim: [-1] é o último item.",
    "Listas podem conter diferentes tipos de dados: números, textos, até outras listas!",
    "Use len(lista) para descobrir quantos itens tem na lista.",
    "Listas são mutáveis: você pode alterar, adicionar ou remover itens depois de criá-las."
  ],
  "keyPoints": [
    "Listas armazenam múltiplos valores em ordem",
    "São criadas com colchetes [ ] e vírgulas",
    "Índices começam do zero (0, 1, 2...)",
    "Use [índice] para acessar um elemento específico",
    "Podem conter diferentes tipos de dados"
  ]
}'::jsonb
where title = 'Listas';
