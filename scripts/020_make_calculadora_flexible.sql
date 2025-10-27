-- ============================================================================
-- Make Math Exercises More Flexible
-- ============================================================================
--
-- This script updates two exercises to allow user creativity:
--
-- 1. "Operações Matemáticas" (Addition)
--    - Currently forces: a=10, b=5, output=15
--    - Will allow: any values, validates addition operation
--
-- 2. "Calculadora Simples" (Multiplication)
--    - Currently forces: largura=8, altura=5, output=40
--    - Will allow: any values, validates multiplication operation
--
-- ============================================================================

-- ============================================================================
-- 1. Update "Operações Matemáticas" - Make addition flexible
-- ============================================================================

update public.module_exercises
set
  -- Change description to allow flexible values
  description = 'Crie duas variáveis com valores numéricos à sua escolha e exiba a soma delas. Use o operador + para somar e crie uma variável "resultado" para guardar o valor.',

  -- Change validation to accept any positive integer
  validation_type = 'regex',
  validation_pattern = '^\d+$',  -- Accepts any positive integer

  -- Update code validation to ensure addition is used
  code_must_contain = ARRAY['a', 'b', 'resultado', '+'],  -- Must have variables and addition
  code_must_not_contain = NULL,  -- Remove specific output restriction

  -- Update code template to be more open
  code_template = '# Crie duas variáveis com números
# Calcule a soma (a + b)
# Exiba o resultado

'
where title = 'Operações Matemáticas';

-- ============================================================================
-- 2. Update "Calculadora Simples" - Make multiplication flexible
-- ============================================================================

update public.module_exercises
set
  -- Change description to allow flexible values
  description = 'Calcule a área de um retângulo. Escolha valores positivos para largura e altura, calcule a área (largura × altura) e exiba o resultado. DICA: Experimente com valores diferentes!',

  -- Change validation to accept any positive integer
  validation_type = 'regex',
  validation_pattern = '^\d+$',  -- Accepts any positive integer: 1, 10, 40, 100, etc.

  -- Update code validation to ensure multiplication is used
  code_must_contain = ARRAY['largura', 'altura', 'area', '*'],  -- Must have variables and multiplication
  code_must_not_contain = NULL,  -- Remove specific output restriction (allow any calculation result)

  -- Update code template to be more open
  code_template = '# Escolha valores para largura e altura
# Calcule a área (largura * altura)
# Exiba o resultado

'
where title = 'Calculadora Simples';

-- ============================================================================
-- Verification
-- ============================================================================

do $$
declare
  v_exercise record;
  v_count integer;
begin
  raise notice '====================================================================';
  raise notice 'FLEXIBLE MATH EXERCISES - VERIFICATION';
  raise notice '====================================================================';
  raise notice '';

  -- Check "Operações Matemáticas"
  select
    title,
    description,
    validation_type,
    validation_pattern,
    code_must_contain
  into v_exercise
  from module_exercises
  where title = 'Operações Matemáticas';

  if found then
    raise notice '✓ EXERCISE 1: Operações Matemáticas';
    raise notice '  Description: %', left(v_exercise.description, 80) || '...';
    raise notice '  Validation: % with pattern "%"', v_exercise.validation_type, v_exercise.validation_pattern;
    raise notice '  Must contain: %', array_to_string(v_exercise.code_must_contain, ', ');
    raise notice '';
    raise notice '  Example solutions:';
    raise notice '    a = 5, b = 3 → Output: 8 ✓';
    raise notice '    a = 100, b = 50 → Output: 150 ✓';
    raise notice '    a = 7, b = 13 → Output: 20 ✓';
    raise notice '';
  else
    raise notice '✗ ERROR: "Operações Matemáticas" not found!';
  end if;

  -- Check "Calculadora Simples"
  select
    title,
    description,
    validation_type,
    validation_pattern,
    code_must_contain
  into v_exercise
  from module_exercises
  where title = 'Calculadora Simples';

  if found then
    raise notice '✓ EXERCISE 2: Calculadora Simples';
    raise notice '  Description: %', left(v_exercise.description, 80) || '...';
    raise notice '  Validation: % with pattern "%"', v_exercise.validation_type, v_exercise.validation_pattern;
    raise notice '  Must contain: %', array_to_string(v_exercise.code_must_contain, ', ');
    raise notice '';
    raise notice '  Example solutions:';
    raise notice '    largura = 8, altura = 5 → Output: 40 ✓';
    raise notice '    largura = 10, altura = 12 → Output: 120 ✓';
    raise notice '    largura = 7, altura = 3 → Output: 21 ✓';
    raise notice '';
  else
    raise notice '✗ ERROR: "Calculadora Simples" not found!';
  end if;

  -- Summary
  select count(*) into v_count
  from module_exercises
  where title in ('Operações Matemáticas', 'Calculadora Simples')
    and validation_type = 'regex'
    and validation_pattern = '^\d+$';

  raise notice '====================================================================';
  if v_count = 2 then
    raise notice 'SUCCESS: Both exercises updated to accept flexible values! ✓';
  else
    raise notice 'WARNING: Only % of 2 exercises were updated! ✗', v_count;
  end if;
  raise notice '====================================================================';
end $$;

-- ============================================================================
-- Notes on Validation
-- ============================================================================
--
-- This exercise now validates:
-- 1. CODE STRUCTURE:
--    - Must contain: "largura" (variable name)
--    - Must contain: "altura" (variable name)
--    - Must contain: "area" (result variable)
--    - Must contain: "*" (multiplication operator)
--
-- 2. OUTPUT FORMAT:
--    - Must be a positive integer: ^\d+$
--    - Examples: "40", "120", "21", "100"
--    - We trust that if the code has multiplication, the result is correct
--
-- Why we trust the user:
-- - Code validation ensures they're using variables and multiplication
-- - If they write "area = largura * altura", the math will be correct
-- - If they try to cheat with "area = 999", that's still learning (they see the pattern)
-- - The goal is to teach the PROCESS, not to catch every possible mistake
--
-- ============================================================================
