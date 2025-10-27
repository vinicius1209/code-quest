# Sistema de Validação Flexível

A partir do Script 018, o CodeQuest suporta diferentes tipos de validação para exercícios, permitindo maior flexibilidade e criatividade nas respostas dos usuários.

## 📋 Tipos de Validação

### 1. **exact_match** (Padrão)
Comparação exata de string. O output deve ser **exatamente igual** ao esperado.

**Quando usar:**
- Exercícios onde o output deve ser específico
- Aprender sintaxe exata
- Validar formatação precisa

**Exemplo:**
```sql
validation_type = 'exact_match'
expected_output = 'Olá, Mundo!'
```

✅ Aceita: `"Olá, Mundo!"`
❌ Rejeita: `"Ola, Mundo!"`, `"Olá, mundo!"`, `"Olá, Mundo! "` (espaço extra)

---

### 2. **regex** (Expressão Regular)
Valida usando pattern matching com regex. Permite flexibilidade mantendo estrutura.

**Quando usar:**
- Usuário pode personalizar parte do output
- Validar formato mas não conteúdo exato
- Aceitar variações controladas

**Exemplo 1: Nome personalizado**
```sql
validation_type = 'regex'
validation_pattern = '^Meu nome é .+$'
```

✅ Aceita:
- `"Meu nome é João"`
- `"Meu nome é Maria Silva"`
- `"Meu nome é Python"`

❌ Rejeita:
- `"Meu nome é "` (sem nome)
- `"meu nome é joão"` (case-sensitive por padrão)
- `"Olá, meu nome é João"` (não começa com "Meu nome é")

**Exemplo 2: Número dentro de range**
```sql
validation_type = 'regex'
validation_pattern = '^[1-9]$|^10$'
```

✅ Aceita: `"1"`, `"5"`, `"10"`
❌ Rejeita: `"0"`, `"11"`, `"5.5"`

**Exemplo 3: Saudação flexível**
```sql
validation_type = 'regex'
validation_pattern = '^(Olá|Oi|Hello), .+!$'
```

✅ Aceita:
- `"Olá, Maria!"`
- `"Oi, João!"`
- `"Hello, World!"`

---

### 3. **contains** (Contém texto)
Valida se o output contém um texto específico, independente de onde apareça.

**Quando usar:**
- Verificar presença de palavra-chave
- Output pode ter texto adicional
- Validação menos restritiva

**Exemplo 1: Deve mencionar Python**
```sql
validation_type = 'contains'
validation_pattern = 'Python'
```

✅ Aceita:
- `"Python é legal"`
- `"Eu amo Python!"`
- `"Estou aprendendo Python na escola"`

❌ Rejeita:
- `"Eu amo programar"`
- `"python"` (case-sensitive)

**Exemplo 2: Deve ter um número**
```sql
validation_type = 'contains'
validation_pattern = 'resultado: '
```

✅ Aceita:
- `"O resultado: 42"`
- `"resultado: 100"`

---

## 🚀 Como Criar Exercícios com Validação Flexível

### Opção 1: Durante seed de exercícios (novo módulo)

```sql
insert into public.module_exercises (
  module_id,
  title,
  description,
  difficulty_level,
  xp_reward,
  code_template,
  expected_output,
  validation_type,
  validation_pattern,
  order_index,
  hints
)
select
  id,
  'Apresente-se',
  'Crie um print() que diga "Meu nome é [seu nome]". Coloque seu nome verdadeiro!',
  1,
  20,
  '# Digite seu nome na mensagem
print("___")',
  '', -- não usado quando validation_type != 'exact_match'
  'regex',
  '^Meu nome é .+$',
  1,
  '["Comece com: Meu nome é", "Adicione seu nome depois de: é"]'::jsonb
from public.modules
where title = 'Olá, Mundo!';
```

### Opção 2: Atualizar exercício existente

```sql
update public.module_exercises
set
  validation_type = 'regex',
  validation_pattern = '^Meu nome é .+$',
  description = 'Exiba seu próprio nome! Use "Meu nome é [seu nome]" substituindo [seu nome] pelo seu nome verdadeiro.'
where title = 'Mensagem Personalizada';
```

---

## 🧪 Testando Padrões Regex

Use esta query para testar se sua regex funciona:

```sql
do $$
declare
  v_pattern text := '^Meu nome é .+$';
  v_test_cases text[] := ARRAY[
    'Meu nome é João',        -- deve passar
    'Meu nome é Maria Silva', -- deve passar
    'Meu nome é ',            -- deve falhar
    'meu nome é joão'         -- deve falhar
  ];
  v_test text;
begin
  foreach v_test in array v_test_cases
  loop
    if v_test ~ v_pattern then
      raise notice '✓ PASS: "%"', v_test;
    else
      raise notice '✗ FAIL: "%"', v_test;
    end if;
  end loop;
end $$;
```

---

## 📚 Padrões Regex Úteis

### Nomes e Textos
```regex
^Meu nome é .+$              # Qualquer nome
^Olá, [A-Z][a-z]+!$          # Nome próprio (primeira letra maiúscula)
^.{3,50}$                    # Texto entre 3 e 50 caracteres
```

### Números
```regex
^\d+$                        # Qualquer número inteiro
^[1-9]\d*$                   # Número positivo (não começa com 0)
^\d+\.\d+$                   # Número decimal (ex: 3.14)
^[1-9]$|^10$                 # Número de 1 a 10
```

### Formatação
```regex
^(Sim|Não)$                  # Sim ou Não (exato)
^(Aprovado|Reprovado)$       # Resultado de nota
^Resultado: \d+$             # "Resultado: " seguido de número
```

### Operações Matemáticas
```regex
^\d+ \+ \d+ = \d+$          # Soma formatada: "2 + 2 = 4"
^O resultado é \d+$          # "O resultado é 42"
```

---

## 🎯 Exemplos Práticos de Exercícios

### Exemplo 1: Saudação Personalizada
```sql
-- Exercício: Print uma saudação com seu nome
validation_type: 'regex'
validation_pattern: '^(Olá|Oi|Hello), .+!$'
description: 'Cumprimente-se! Use Olá, Oi ou Hello, seguido do seu nome e !'

-- Aceita:
-- "Olá, Maria!"
-- "Oi, João!"
-- "Hello, World!"
```

### Exemplo 2: Idade Válida
```sql
-- Exercício: Print sua idade (entre 1 e 150)
validation_type: 'regex'
validation_pattern: '^([1-9]|[1-9]\d|1[0-4]\d|150)$'
description: 'Print sua idade (número entre 1 e 150)'

-- Aceita: "5", "18", "25", "100", "150"
-- Rejeita: "0", "151", "abc", "25.5"
```

### Exemplo 3: Resultado de Cálculo
```sql
-- Exercício: Calcule 5 + 3 e exiba "O resultado é X"
validation_type: 'regex'
validation_pattern: '^O resultado é 8$'
description: 'Calcule 5 + 3 e exiba: "O resultado é [resultado]"'

-- Aceita apenas: "O resultado é 8"
```

### Exemplo 4: Menção de Palavra-Chave
```sql
-- Exercício: Fale sobre Python
validation_type: 'contains'
validation_pattern: 'Python'
description: 'Escreva uma frase sobre Python (deve conter a palavra Python)'

-- Aceita qualquer texto que contenha "Python":
-- "Python é incrível"
-- "Estou aprendendo Python"
-- "Minha linguagem favorita é Python!"
```

---

## ⚠️ Cuidados e Boas Práticas

### ❌ Evite
```sql
-- Regex muito permissivo
validation_pattern: '.*'  -- Aceita TUDO

-- Regex muito restritivo
validation_pattern: '^João Silva$'  -- Só aceita esse nome exato

-- Regex confuso
validation_pattern: '^(?=.*\d)(?=.*[a-z])(?=.*[A-Z]).{8,}$'  -- Muito complexo
```

### ✅ Prefira
```sql
-- Claro e específico
validation_pattern: '^Meu nome é .+$'

-- Com limites razoáveis
validation_pattern: '^.{3,100}$'  -- Entre 3 e 100 caracteres

-- Case-insensitive quando faz sentido
validation_pattern: '(?i)^python$'  -- Aceita "python", "Python", "PYTHON"
```

---

## 🔧 Troubleshooting

### Problema: Regex não está funcionando
```sql
-- Teste sua regex no PostgreSQL:
select 'Meu nome é João' ~ '^Meu nome é .+$';  -- deve retornar true
```

### Problema: Barra invertida sendo escapada
```javascript
// No JavaScript, use string raw ou escape duplo:
const pattern = '^\\d+$'  // ou
const pattern = String.raw`^\d+$`
```

### Problema: Case sensitivity
```regex
# Case-sensitive (padrão):
^Python$  # Só aceita "Python"

# Case-insensitive:
(?i)^python$  # Aceita "python", "Python", "PYTHON"
```

---

## 📊 Verificar Exercícios com Validação Customizada

```sql
-- Ver todos os exercícios e seus tipos de validação:
select
  m.title as module,
  me.title as exercise,
  me.validation_type,
  case
    when me.validation_type = 'exact_match' then me.expected_output
    when me.validation_type = 'regex' then me.validation_pattern
    when me.validation_type = 'contains' then me.validation_pattern
  end as validation_rule
from module_exercises me
join modules m on m.id = me.module_id
order by m.order_index, me.order_index;
```

---

## 🎓 Quando Usar Cada Tipo

| Cenário | Tipo Recomendado | Exemplo |
|---------|------------------|---------|
| Output fixo e específico | `exact_match` | "Olá, Mundo!" |
| Personalização controlada | `regex` | "Meu nome é [nome]" |
| Verificar palavra-chave | `contains` | Deve mencionar "Python" |
| Range de números | `regex` | Número entre 1-100 |
| Formato flexível | `regex` | "Resultado: X" ou "O resultado é X" |
| Multiple choice | `regex` | "Sim\|Não" |

---

## 📝 Changelog

**Script 018:** Sistema de validação flexível implementado
- Adicionados campos `validation_type` e `validation_pattern`
- Exercício "Mensagem Personalizada" atualizado para usar regex
- Suporte a três tipos: exact_match, regex, contains
