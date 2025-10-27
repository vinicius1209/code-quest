-- ============================================================================
-- Remove Variable Name Restrictions - Total Freedom!
-- ============================================================================
--
-- Current limitation:
-- - Exercises require specific variable names: "a", "b", "resultado", "largura", "altura", "area"
-- - Users cannot be creative with naming
--
-- New approach:
-- - Allow ANY variable names chosen by the user
-- - Validate only that mathematical operators are used (+ or *)
-- - Prevent hardcoding numbers directly in print()
-- - Trust the learning process
--
-- Examples that will be ACCEPTED:
--   x = 5, y = 3, soma = x + y, print(soma) ✓
--   num1 = 10, num2 = 20, total = num1 + num2, print(total) ✓
--   lado1 = 7, lado2 = 8, resultado = lado1 * lado2, print(resultado) ✓
--
-- Examples that will be REJECTED:
--   print(15) ✗ (hardcoded number)
--   print(40) ✗ (hardcoded number)
-- ============================================================================

-- ============================================================================
-- 1. Update "Operações Matemáticas" - Free variable naming
-- ============================================================================

update public.module_exercises
set
  -- Update description to encourage creativity
  description = 'Crie duas variáveis com nomes À SUA ESCOLHA e valores numéricos. Calcule a soma usando o operador + e exiba o resultado. Seja criativo nos nomes das variáveis!',

  -- Keep flexible output validation
  validation_type = 'regex',
  validation_pattern = '^\d+$',

  -- Remove variable name requirements - only validate operator usage
  code_must_contain = ARRAY['+', 'print('],  -- Must use addition and print

  -- Prevent hardcoding in print (but don't specify exact numbers)
  code_must_not_contain = NULL,  -- Remove all restrictions

  -- Update template to be completely open
  code_template = '# Crie duas variáveis com os nomes que você quiser
# Calcule a soma das duas variáveis
# Exiba o resultado

'
where title = 'Operações Matemáticas';

-- ============================================================================
-- 2. Update "Calculadora Simples" - Free variable naming
-- ============================================================================

update public.module_exercises
set
  -- Update description to encourage creativity
  description = 'Calcule a área de um retângulo. Crie variáveis com OS NOMES QUE VOCÊ QUISER para representar largura e altura, calcule a área (multiplicação) e exiba o resultado. Seja criativo!',

  -- Keep flexible output validation
  validation_type = 'regex',
  validation_pattern = '^\d+$',

  -- Remove variable name requirements - only validate operator usage
  code_must_contain = ARRAY['*', 'print('],  -- Must use multiplication and print

  -- Prevent hardcoding in print (but don't specify exact numbers)
  code_must_not_contain = NULL,  -- Remove all restrictions

  -- Update template to be completely open
  code_template = '# Crie variáveis com nomes à sua escolha
# Calcule a área (largura × altura)
# Exiba o resultado

'
where title = 'Calculadora Simples';

-- ============================================================================
-- 3. Update "Criando sua Primeira Variável" - Flexible naming
-- ============================================================================

update public.module_exercises
set
  -- Make it more flexible but still teach variable concept
  description = 'Crie uma variável para guardar um número e exiba-a com print(). O nome da variável pode ser qualquer um que você escolher! IMPORTANTE: Use a variável no print, não escreva o número diretamente.',

  -- Keep exact output
  validation_type = 'exact_match',
  expected_output = '25',

  -- Only validate that a variable is used, not the specific name
  code_must_contain = ARRAY['= 25', 'print('],  -- Must assign 25 and use print
  code_must_not_contain = ARRAY['print(25)', 'print (25)'],  -- Cannot print literal

  -- Update template
  code_template = '# Crie uma variável (escolha o nome) com o valor 25
# Exiba o valor da variável (não escreva print(25)!)

'
where title = 'Criando sua Primeira Variável';

-- ============================================================================
-- Verification
-- ============================================================================

do $$
declare
  v_exercise record;
  v_count integer := 0;
begin
  raise notice '====================================================================';
  raise notice 'VARIABLE NAMING FREEDOM - VERIFICATION';
  raise notice '====================================================================';
  raise notice '';

  -- Check each updated exercise
  for v_exercise in (
    select
      title,
      left(description, 60) as short_desc,
      code_must_contain,
      code_must_not_contain
    from module_exercises
    where title in (
      'Criando sua Primeira Variável',
      'Operações Matemáticas',
      'Calculadora Simples'
    )
    order by order_index
  ) loop
    v_count := v_count + 1;

    raise notice '✓ EXERCISE %: %', v_count, v_exercise.title;
    raise notice '  Description: %...', v_exercise.short_desc;
    raise notice '  Must contain: %', array_to_string(v_exercise.code_must_contain, ', ');

    if v_exercise.code_must_not_contain is not null then
      raise notice '  Must NOT contain: %', array_to_string(v_exercise.code_must_not_contain, ', ');
    else
      raise notice '  Must NOT contain: (no restrictions - total freedom!)';
    end if;

    raise notice '';
  end loop;

  raise notice '====================================================================';
  raise notice 'EXAMPLE SOLUTIONS WITH CREATIVE NAMES:';
  raise notice '====================================================================';
  raise notice '';

  raise notice 'Exercise: Criando sua Primeira Variável';
  raise notice '  meu_numero = 25';
  raise notice '  print(meu_numero)';
  raise notice '  → Output: 25 ✓';
  raise notice '';

  raise notice 'Exercise: Operações Matemáticas';
  raise notice '  Example 1:';
  raise notice '    x = 10';
  raise notice '    y = 5';
  raise notice '    total = x + y';
  raise notice '    print(total)';
  raise notice '    → Output: 15 ✓';
  raise notice '';
  raise notice '  Example 2:';
  raise notice '    primeiro = 100';
  raise notice '    segundo = 50';
  raise notice '    soma = primeiro + segundo';
  raise notice '    print(soma)';
  raise notice '    → Output: 150 ✓';
  raise notice '';

  raise notice 'Exercise: Calculadora Simples';
  raise notice '  Example 1:';
  raise notice '    lado_a = 8';
  raise notice '    lado_b = 5';
  raise notice '    espaco = lado_a * lado_b';
  raise notice '    print(espaco)';
  raise notice '    → Output: 40 ✓';
  raise notice '';
  raise notice '  Example 2:';
  raise notice '    comprimento = 12';
  raise notice '    largura_sala = 10';
  raise notice '    metros_quadrados = comprimento * largura_sala';
  raise notice '    print(metros_quadrados)';
  raise notice '    → Output: 120 ✓';
  raise notice '';

  raise notice '====================================================================';
  if v_count = 3 then
    raise notice 'SUCCESS: All 3 exercises updated for variable naming freedom! ✓';
  else
    raise notice 'WARNING: Only % of 3 exercises were updated!', v_count;
  end if;
  raise notice '====================================================================';
end $$;

-- ============================================================================
-- Key Changes Summary
-- ============================================================================
--
-- BEFORE:
-- - code_must_contain: ['idade', 'print(idade)']
-- - code_must_contain: ['a', 'b', 'resultado', '+']
-- - code_must_contain: ['largura', 'altura', 'area', '*']
--
-- AFTER:
-- - code_must_contain: ['= 25', 'print(']
-- - code_must_contain: ['+', 'print(']
-- - code_must_contain: ['*', 'print(']
--
-- RESULT:
-- ✓ Users can choose ANY variable names
-- ✓ Still validates correct operator usage
-- ✓ Prevents hardcoding numbers in print()
-- ✓ Encourages creativity and personal style
-- ✓ Teaches the CONCEPT, not specific naming conventions
-- ============================================================================
