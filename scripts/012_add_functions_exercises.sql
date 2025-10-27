-- Add exercises for Functions and Methods module

-- Exercise 1: Creating a Simple Function (Easy) - Focus on output, not function name
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Contagem Regressiva',
  'Crie uma função (escolha o nome que quiser) que exibe "3, 2, 1, Vai!" na tela. Depois, chame essa função.',
  1,
  50,
  '# Crie uma função que exibe "3, 2, 1, Vai!"
# Escolha o nome que quiser para a função
def ___():
    print("3, 2, 1, Vai!")

# Chame sua função aqui
___()',
  '3, 2, 1, Vai!',
  1,
  '["Você pode dar qualquer nome para a função (ex: contagem, iniciar, etc)", "Use def nome_funcao(): para criar", "Não esqueça de chamar a função no final", "print() já está pronto, só complete o nome da função"]'::jsonb
from public.modules where title = 'Funções e Métodos';

-- Exercise 2: Function with Parameters (Medium) - Focus on logic, flexible naming
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Verificador de Aprovação',
  'Crie uma função que recebe uma nota e retorna "Aprovado" se a nota for >= 7, ou "Reprovado" se for menor. Teste com nota 8.',
  2,
  60,
  '# Crie uma função que verifica aprovação
# Escolha o nome da função (ex: verificar, checar, etc)
def ___(nota):


# Teste com nota 8
resultado = ___(8)
print(resultado)',
  'Aprovado',
  2,
  '["A função deve receber um parâmetro (nota)", "Use if/else dentro da função", "Nota >= 7 retorna Aprovado", "Nota < 7 retorna Reprovado", "Não esqueça de chamar a função com o valor 8"]'::jsonb
from public.modules where title = 'Funções e Métodos';

-- Exercise 3: Function with Multiple Parameters (Hard) - Complete freedom
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Conversor de Temperatura',
  'Crie uma função que recebe temperatura em Celsius e retorna em Fahrenheit. Fórmula: F = C * 1.8 + 32. Teste com 25 graus Celsius.',
  3,
  90,
  '# Crie uma função para converter Celsius para Fahrenheit
# Escolha o nome da função e dos parâmetros
# Fórmula: fahrenheit = celsius * 1.8 + 32

def ___(___):
    ___ = ___ * 1.8 + 32
    return ___

# Teste com 25 graus Celsius
resultado = ___(25)
print(resultado)',
  '77.0',
  3,
  '["Dê um nome descritivo para sua função (ex: celsius_para_fahrenheit, converter, etc)", "A função recebe um parâmetro (temperatura em Celsius)", "Multiplique por 1.8 e depois some 32", "Use return para devolver o resultado", "25°C = 77°F"]'::jsonb
from public.modules where title = 'Funções e Métodos';
