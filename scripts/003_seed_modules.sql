-- Seed initial modules
insert into public.modules (title, description, difficulty_level, xp_reward, code_template, expected_output, order_index) values
(
  'Olá, Mundo!',
  'Aprenda a exibir mensagens na tela usando print(). Este é o primeiro passo de todo programador!',
  1,
  50,
  '# Escreva um código que exiba "Olá, Mundo!" na tela
print("___")',
  'Olá, Mundo!',
  1
),
(
  'Variáveis e Números',
  'Aprenda a armazenar valores em variáveis e fazer operações matemáticas básicas.',
  1,
  75,
  '# Crie uma variável chamada idade com o valor 25
# Depois, exiba o valor da variável
idade = ___
print(___)',
  '25',
  2
),
(
  'Condições: if e else',
  'Aprenda a tomar decisões no código usando if e else.',
  2,
  100,
  '# Complete o código para verificar se um número é positivo
numero = 10
if numero ___ 0:
    print("Positivo")
else:
    print("Negativo")',
  'Positivo',
  3
),
(
  'Loops: for',
  'Aprenda a repetir ações usando loops for.',
  2,
  125,
  '# Use um loop for para exibir os números de 1 a 5
for i in range(___, ___):
    print(i)',
  '1
2
3
4
5',
  4
),
(
  'Listas',
  'Aprenda a trabalhar com listas para armazenar múltiplos valores.',
  3,
  175,
  '# Crie uma lista com os números 10, 20, 30
# Depois, exiba o segundo elemento da lista
numeros = [___, ___, ___]
print(numeros[___])',
  '20',
  5
);
