-- ============================================================================
-- Fix Code Validation for Variáveis e Números Exercises
-- ============================================================================
--
-- Problem:
-- The new exercises added in script 015 (Calculando Descontos, Média de Notas,
-- Área do Quadrado, Cálculo Completo) only validate OUTPUT, not CODE.
--
-- Examples of cheating that are currently accepted:
--   - Média de Notas: print(9.0) ✗ (should calculate 8+9+10 / 3)
--   - Calculando Descontos: print(70) ✗ (should calculate 100 - 30)
--   - Área do Quadrado: print(49) ✗ (should calculate 7 ** 2)
--   - Cálculo Completo: print(135) ✗ (should calculate 200 - 75 + 10)
--
-- Solution:
-- Add code validation to ensure mathematical operations are used.
-- Allow flexible variable naming but require operators.
-- ============================================================================

-- ============================================================================
-- 1. Fix "Calculando Descontos" - Must use subtraction
-- ============================================================================

update public.module_exercises
set
  code_must_contain = ARRAY['-', 'print('],  -- Must use subtraction operator
  code_must_not_contain = ARRAY['print(70)', 'print (70)'],  -- Cannot hardcode result

  -- Update description to be clear
  description = 'Um produto custa R$ 100 e tem um desconto de R$ 30. Use variáveis (nomes à sua escolha) e o operador - (menos) para calcular o preço final. Exiba o resultado.'

where title = 'Calculando Descontos';

-- ============================================================================
-- 2. Fix "Média de Notas" - Must use addition AND division
-- ============================================================================

update public.module_exercises
set
  code_must_contain = ARRAY['+', '/', 'print('],  -- Must use addition and division
  code_must_not_contain = ARRAY['print(9.0)', 'print(9)', 'print (9.0)', 'print (9)'],  -- Cannot hardcode result

  -- Update description to be clear
  description = 'Um aluno tirou 8, 9 e 10 em três provas. Use variáveis (nomes à sua escolha) para guardar as notas, calcule a média (soma ÷ quantidade) usando os operadores + e /, e exiba o resultado.'

where title = 'Média de Notas';

-- ============================================================================
-- 3. Fix "Área do Quadrado" - Must use exponentiation
-- ============================================================================

update public.module_exercises
set
  code_must_contain = ARRAY['**', 'print('],  -- Must use exponentiation operator
  code_must_not_contain = ARRAY['print(49)', 'print (49)'],  -- Cannot hardcode result

  -- Update description to be clear
  description = 'Calcule a área de um quadrado com lado de 7 metros. Use uma variável (nome à sua escolha) para o lado e o operador ** (potenciação) para elevar ao quadrado. Exiba o resultado.'

where title = 'Área do Quadrado';

-- ============================================================================
-- 4. Fix "Cálculo Completo" - Must use multiple operators
-- ============================================================================

update public.module_exercises
set
  code_must_contain = ARRAY['*', '-', '+', 'print('],  -- Must use multiplication, subtraction, addition
  code_must_not_contain = ARRAY['print(135)', 'print (135)'],  -- Cannot hardcode result

  -- Update description to be clear
  description = 'Você tem R$ 200. Comprou 3 itens de R$ 25 cada e ganhou um cashback de R$ 10. Use variáveis (nomes à sua escolha) e os operadores *, - e + para calcular quanto sobrou. Exiba o resultado.'

where title = 'Cálculo Completo';

-- ============================================================================
-- Verification
-- ============================================================================

do $$
declare
  v_exercise record;
  v_count integer := 0;
begin
  raise notice '====================================================================';
  raise notice 'VARIÁVEIS E NÚMEROS - CODE VALIDATION FIX';
  raise notice '====================================================================';
  raise notice '';

  -- Check each updated exercise
  for v_exercise in (
    select
      title,
      left(description, 70) as short_desc,
      code_must_contain,
      code_must_not_contain,
      expected_output
    from module_exercises
    where title in (
      'Calculando Descontos',
      'Média de Notas',
      'Área do Quadrado',
      'Cálculo Completo'
    )
    order by order_index
  ) loop
    v_count := v_count + 1;

    raise notice '✓ EXERCISE %: %', v_count, v_exercise.title;
    raise notice '  Description: %...', v_exercise.short_desc;
    raise notice '  Expected Output: %', v_exercise.expected_output;
    raise notice '  Must contain operators: %', array_to_string(v_exercise.code_must_contain, ', ');
    raise notice '  Cannot hardcode: %', array_to_string(v_exercise.code_must_not_contain, ', ');
    raise notice '';
  end loop;

  raise notice '====================================================================';
  raise notice 'EXAMPLES OF VALID VS INVALID CODE:';
  raise notice '====================================================================';
  raise notice '';

  raise notice 'Exercise: Média de Notas';
  raise notice '  ✗ INVALID (hardcoded):';
  raise notice '    print(9.0)';
  raise notice '';
  raise notice '  ✓ VALID (calculated):';
  raise notice '    nota1 = 8';
  raise notice '    nota2 = 9';
  raise notice '    nota3 = 10';
  raise notice '    media = (nota1 + nota2 + nota3) / 3';
  raise notice '    print(media)';
  raise notice '';

  raise notice 'Exercise: Calculando Descontos';
  raise notice '  ✗ INVALID (hardcoded):';
  raise notice '    print(70)';
  raise notice '';
  raise notice '  ✓ VALID (calculated):';
  raise notice '    preco = 100';
  raise notice '    desconto = 30';
  raise notice '    final = preco - desconto';
  raise notice '    print(final)';
  raise notice '';

  raise notice 'Exercise: Área do Quadrado';
  raise notice '  ✗ INVALID (hardcoded):';
  raise notice '    print(49)';
  raise notice '';
  raise notice '  ✓ VALID (calculated):';
  raise notice '    lado = 7';
  raise notice '    area = lado ** 2';
  raise notice '    print(area)';
  raise notice '';

  raise notice 'Exercise: Cálculo Completo';
  raise notice '  ✗ INVALID (hardcoded):';
  raise notice '    print(135)';
  raise notice '';
  raise notice '  ✓ VALID (calculated):';
  raise notice '    dinheiro = 200';
  raise notice '    gasto = 3 * 25';
  raise notice '    cashback = 10';
  raise notice '    sobrou = dinheiro - gasto + cashback';
  raise notice '    print(sobrou)';
  raise notice '';

  raise notice '====================================================================';
  if v_count = 4 then
    raise notice 'SUCCESS: All 4 exercises now have code validation! ✓';
  else
    raise notice 'WARNING: Only % of 4 exercises were updated!', v_count;
  end if;
  raise notice '====================================================================';
end $$;

-- ============================================================================
-- Summary of Changes
-- ============================================================================
--
-- Exercise                | Operators Required | Cannot Hardcode
-- ------------------------|--------------------|-----------------
-- Calculando Descontos    | -                  | print(70)
-- Média de Notas          | +, /               | print(9.0), print(9)
-- Área do Quadrado        | **                 | print(49)
-- Cálculo Completo        | *, -, +            | print(135)
--
-- All exercises now:
-- ✓ Validate that operators are used in code
-- ✓ Prevent hardcoding the answer
-- ✓ Allow flexible variable naming
-- ✓ Teach proper calculation methods
-- ============================================================================
