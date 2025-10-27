-- Seed exercises for all modules
-- Note: This assumes modules exist from 003_seed_modules.sql

-- Module 1: Olá, Mundo! - 3 exercises
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Seu Primeiro Print',
  'Exiba a mensagem "Olá, Mundo!" na tela usando o comando print().',
  1,
  15,
  '# Escreva um código que exiba "Olá, Mundo!" na tela
print("___")',
  'Olá, Mundo!',
  1,
  '["Lembre-se de usar aspas ao redor do texto", "O texto deve ser exatamente: Olá, Mundo!"]'::jsonb
from public.modules where title = 'Olá, Mundo!';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Mensagem Personalizada',
  'Agora exiba seu próprio nome! Crie um print() que mostre "Meu nome é [seu nome]".',
  1,
  15,
  '# Exiba "Meu nome é Python" na tela
print("___")',
  'Meu nome é Python',
  2,
  '["Use aspas duplas ou simples", "Copie o texto exatamente como pedido"]'::jsonb
from public.modules where title = 'Olá, Mundo!';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Múltiplas Linhas',
  'Use dois comandos print() para exibir uma mensagem em duas linhas.',
  2,
  20,
  '# Exiba "Bem-vindo" na primeira linha
# e "ao Python!" na segunda linha
print("___")
print("___")',
  'Bem-vindo
ao Python!',
  3,
  '["Cada print() cria uma nova linha automaticamente", "Use um print() para cada linha"]'::jsonb
from public.modules where title = 'Olá, Mundo!';

-- Module 2: Variáveis e Números - 3 exercises
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Criando sua Primeira Variável',
  'Crie uma variável chamada "idade" com o valor 25 e exiba-a.',
  1,
  20,
  '# Crie uma variável chamada idade com o valor 25
idade = ___
# Exiba o valor da variável
print(___)',
  '25',
  1,
  '["Use = para atribuir valores", "print(idade) exibe o valor da variável"]'::jsonb
from public.modules where title = 'Variáveis e Números';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Operações Matemáticas',
  'Crie duas variáveis cuja a soma resulte em 25, e exiba a soma delas.',
  2,
  25,
  '# Crie duas variáveis
a = ___
b = ___
# Calcule e exiba a soma
resultado = a ___ b
print(___)',
  '15',
  2,
  '["Use + para somar", "resultado = a + b", "Não esqueça de dar print no resultado"]'::jsonb
from public.modules where title = 'Variáveis e Números';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Calculadora Simples',
  'Calcule a área de um retângulo (largura=8, altura=5) e exiba o resultado.',
  2,
  30,
  '# Defina as dimensões
largura = ___
altura = ___
# Calcule a área (largura * altura)
area = ___
print(___)',
  '40',
  3,
  '["Área do retângulo = largura * altura", "Use o operador * para multiplicar", "8 * 5 = 40"]'::jsonb
from public.modules where title = 'Variáveis e Números';

-- Module 3: Condições: if e else - 3 exercises
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Número Positivo',
  'Verifique se um número é maior que zero e exiba "Positivo".',
  1,
  25,
  '# Complete a condição
numero = 10
if numero ___ 0:
    print("Positivo")',
  'Positivo',
  1,
  '["Use > para maior que", "Não esqueça os dois pontos (:)", "A indentação é importante!"]'::jsonb
from public.modules where title = 'Condições: if e else';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Maior de Idade',
  'Verifique se uma pessoa é maior de idade (>=18). Exiba "Maior" ou "Menor".',
  2,
  35,
  '# Complete o código
idade = 20
if idade ___ 18:
    print("___")
else:
    print("___")',
  'Maior',
  2,
  '["Use >= para maior ou igual", "Primeiro print para quando é >= 18", "Segundo print para quando é < 18"]'::jsonb
from public.modules where title = 'Condições: if e else';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Par ou Ímpar',
  'Verifique se um número é par ou ímpar usando o operador % (resto da divisão).',
  3,
  40,
  '# Verifique se o número é par (divisível por 2)
numero = 8
if numero ___ 2 == 0:
    print("Par")
else:
    print("Ímpar")',
  'Par',
  3,
  '["Use % para obter o resto da divisão", "Se numero % 2 == 0, é par", "8 dividido por 2 tem resto 0"]'::jsonb
from public.modules where title = 'Condições: if e else';

-- Module 4: Loops: for - 3 exercises
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Contando até 3',
  'Use um loop for para exibir os números 1, 2 e 3.',
  1,
  30,
  '# Complete o range para contar de 1 a 3
for i in range(___, ___):
    print(i)',
  '1
2
3',
  1,
  '["range(1, 4) gera 1, 2, 3", "O último número não é incluído!", "Lembre da indentação no print"]'::jsonb
from public.modules where title = 'Loops: for';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Contando de 1 a 5',
  'Exiba os números de 1 a 5 usando um loop for.',
  2,
  40,
  '# Use loop for com range
for ___ in range(___, ___):
    print(___)',
  '1
2
3
4
5',
  2,
  '["range(1, 6) para números de 1 a 5", "Use uma variável como i ou num no for", "print(i) exibe cada número"]'::jsonb
from public.modules where title = 'Loops: for';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Tabuada do 2',
  'Exiba os 5 primeiros múltiplos de 2 (2, 4, 6, 8, 10).',
  3,
  45,
  '# Use um loop e multiplicação
for i in range(___, ___):
    resultado = i ___ 2
    print(___)',
  '2
4
6
8
10',
  3,
  '["Loop de 1 a 5: range(1, 6)", "Multiplique i * 2", "Exiba o resultado de cada multiplicação"]'::jsonb
from public.modules where title = 'Loops: for';

-- Module 5: Listas - 3 exercises
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Criando uma Lista',
  'Crie uma lista com os números 10, 20, 30 e exiba o segundo elemento.',
  1,
  35,
  '# Crie a lista
numeros = [___, ___, ___]
# Exiba o segundo elemento (índice 1)
print(numeros[___])',
  '20',
  1,
  '["Listas usam colchetes [ ]", "Índices começam em 0", "Segundo elemento está no índice 1"]'::jsonb
from public.modules where title = 'Listas';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Primeiro e Último',
  'Crie uma lista com as frutas: maçã, banana, laranja. Exiba a primeira e a última.',
  2,
  45,
  '# Crie a lista de frutas
frutas = [___, ___, ___]
# Exiba a primeira fruta
print(frutas[___])
# Exiba a última fruta
print(frutas[___])',
  'maçã
laranja',
  2,
  '["Use aspas para textos", "Primeiro elemento: índice 0", "Último elemento: índice -1 ou 2"]'::jsonb
from public.modules where title = 'Listas';

insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Iterando numa Lista',
  'Crie uma lista [5, 10, 15] e use um loop para exibir cada elemento.',
  3,
  50,
  '# Crie a lista
numeros = [___, ___, ___]
# Use loop para exibir cada número
for ___ in ___:
    print(___)',
  '5
10
15',
  3,
  '["for num in numeros: itera sobre a lista", "print(num) exibe cada elemento", "Não precisa usar índices aqui"]'::jsonb
from public.modules where title = 'Listas';
