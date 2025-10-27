-- ============================================================================
-- Add more exercises to Module 2: Variáveis e Números
-- ============================================================================
--
-- Current exercises (3 total, 75 XP):
-- 1. Criando sua Primeira Variável - 20 XP
-- 2. Operações Matemáticas - 25 XP
-- 3. Calculadora Simples - 30 XP
--
-- Adding 4 new exercises with more math operations and creative freedom:
-- 4. Calculando Descontos - 20 XP (subtraction)
-- 5. Média de Notas - 25 XP (division)
-- 6. Área do Quadrado - 30 XP (exponentiation)
-- 7. Cálculo Completo - 35 XP (combined operations)
--
-- New total: 7 exercises, 185 XP (was 75 XP, adding 110 XP)
-- ============================================================================

-- ============================================================================
-- Exercise 4: Calculando Descontos (Subtraction)
-- ============================================================================
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Calculando Descontos',
  'Um produto custa R$ 100 e tem um desconto de R$ 30. Calcule o preço final e exiba o resultado.',
  2,
  20,
  '# Calcule o preço final após o desconto
# Preço original: 100
# Desconto: 30
# Exiba o preço final

',
  '70',
  4,
  '["Crie variáveis para o preço original e o desconto", "Use o operador - (menos) para subtrair", "Preço final = preço original - desconto", "Exiba o resultado com print()"]'::jsonb
from public.modules where title = 'Variáveis e Números';

-- ============================================================================
-- Exercise 5: Média de Notas (Division)
-- ============================================================================
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Média de Notas',
  'Um aluno tirou 8, 9 e 10 em três provas. Calcule a média dessas notas e exiba o resultado.',
  2,
  25,
  '# Calcule a média de três notas: 8, 9 e 10
# Média = soma das notas dividido pela quantidade
# Exiba o resultado

',
  '9.0',
  5,
  '["Crie variáveis para cada nota ou para a soma", "Use o operador / (barra) para dividir", "Soma: 8 + 9 + 10 = 27", "Média: 27 / 3 = 9.0", "O resultado deve ser 9.0 (com decimal)"]'::jsonb
from public.modules where title = 'Variáveis e Números';

-- ============================================================================
-- Exercise 6: Área do Quadrado (Exponentiation)
-- ============================================================================
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Área do Quadrado',
  'Calcule a área de um quadrado com lado de 7 metros. Use a potenciação para elevar ao quadrado.',
  3,
  30,
  '# Calcule a área de um quadrado com lado = 7
# Área do quadrado = lado × lado = lado²
# Use o operador ** para potenciação
# Exiba o resultado

',
  '49',
  6,
  '["Área do quadrado = lado * lado ou lado ** 2", "O operador ** eleva um número a uma potência", "7 elevado ao quadrado = 7 ** 2 = 49", "Escolha o nome que quiser para suas variáveis"]'::jsonb
from public.modules where title = 'Variáveis e Números';

-- ============================================================================
-- Exercise 7: Cálculo Completo (Combined Operations)
-- ============================================================================
insert into public.module_exercises (module_id, title, description, difficulty_level, xp_reward, code_template, expected_output, order_index, hints)
select
  id,
  'Cálculo Completo',
  'Você tem R$ 200. Comprou 3 itens de R$ 25 cada e ganhou um cashback de R$ 10. Quanto sobrou?',
  3,
  35,
  '# Resolva este problema:
# - Você tinha: R$ 200
# - Comprou 3 itens de R$ 25 cada
# - Recebeu R$ 10 de cashback
# Quanto sobrou no final?
# Exiba o resultado

',
  '135',
  7,
  '["Calcule o gasto total: 3 * 25 = 75", "Subtraia do valor inicial: 200 - 75 = 125", "Some o cashback: 125 + 10 = 135", "Você pode fazer tudo em uma linha ou usar várias variáveis", "Use os operadores: *, -, +"]'::jsonb
from public.modules where title = 'Variáveis e Números';

-- ============================================================================
-- Update module XP reward to reflect new total
-- ============================================================================
-- Module 2 now has: 20 + 25 + 30 + 20 + 25 + 30 + 35 = 185 XP
update public.modules
set xp_reward = 185
where title = 'Variáveis e Números';

-- ============================================================================
-- POST-EXECUTION VERIFICATION
-- ============================================================================
do $$
declare
  v_exercise_count integer;
  v_total_xp integer;
  v_module_xp integer;
begin
  -- Count exercises for this module
  select count(*) into v_exercise_count
  from module_exercises me
  join modules m on m.id = me.module_id
  where m.title = 'Variáveis e Números';

  -- Sum exercise XP
  select coalesce(sum(me.xp_reward), 0) into v_total_xp
  from module_exercises me
  join modules m on m.id = me.module_id
  where m.title = 'Variáveis e Números';

  -- Get module declared XP
  select xp_reward into v_module_xp
  from modules
  where title = 'Variáveis e Números';

  raise notice '====================================================================';
  raise notice 'MODULE 2: Variáveis e Números - VERIFICATION';
  raise notice '====================================================================';
  raise notice 'Exercise Count: %', v_exercise_count;
  raise notice 'Total Exercise XP: %', v_total_xp;
  raise notice 'Module Declared XP: %', v_module_xp;
  raise notice 'Difference: % XP %', v_module_xp - v_total_xp,
    case when v_module_xp - v_total_xp = 0 then '✓' else '✗' end;
  raise notice '====================================================================';

  if v_exercise_count = 7 and v_total_xp = 185 and v_module_xp = 185 then
    raise notice 'SUCCESS: All exercises added and XP aligned! ✓';
  else
    raise notice 'WARNING: Verification failed! ✗';
  end if;
  raise notice '====================================================================';
end $$;

-- ============================================================================
-- VERIFICATION QUERY (Optional)
-- ============================================================================
-- Run this query to see all exercises:
--
-- select
--   me.order_index,
--   me.title,
--   me.difficulty_level,
--   me.xp_reward,
--   me.description
-- from module_exercises me
-- join modules m on m.id = me.module_id
-- where m.title = 'Variáveis e Números'
-- order by me.order_index;
