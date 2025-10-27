-- ============================================================================
-- Add Code-Source Validation System
-- ============================================================================
--
-- This migration adds validation of the CODE ITSELF, not just the output.
-- Useful for exercises where we want to ensure users follow specific practices:
-- - Creating and using variables (not hardcoding values)
-- - Using specific functions or methods
-- - Following proper syntax patterns
--
-- Example problem:
-- Exercise: "Create variable 'idade = 25' and print it"
-- Wrong but accepted: print(25)  # Output: 25 ✓ but doesn't use variable!
-- Correct: idade = 25; print(idade)  # Output: 25 ✓ and uses variable ✓
-- ============================================================================

-- Add code validation columns
alter table public.module_exercises
add column if not exists code_must_contain text[],
add column if not exists code_must_not_contain text[];

-- Add helpful comments
comment on column public.module_exercises.code_must_contain is
  'Array of strings/patterns that must be present in the code. Example: ["idade", "print(idade)"]';

comment on column public.module_exercises.code_must_not_contain is
  'Array of strings/patterns that must NOT be present in the code. Example: ["print(25)"]';

-- ============================================================================
-- Fix "Criando sua Primeira Variável" exercise
-- ============================================================================
-- Problem: Accepts print(25) when should require variable usage

update public.module_exercises
set
  code_must_contain = ARRAY['idade', 'print(idade)'],
  code_must_not_contain = ARRAY['print(25)'],
  description = 'Crie uma variável chamada "idade" com o valor 25 e exiba-a usando print(idade). IMPORTANTE: Você deve usar a variável, não pode simplesmente escrever print(25)!'
where title = 'Criando sua Primeira Variável';

-- ============================================================================
-- Fix similar issues in other exercises
-- ============================================================================

-- "Operações Matemáticas" - Must use variables, not hardcode 15
update public.module_exercises
set
  code_must_contain = ARRAY['a =', 'b =', 'resultado'],
  code_must_not_contain = ARRAY['print(15)'],
  description = 'Crie duas variáveis (a=10 e b=5) e exiba a soma delas. Use variáveis para fazer o cálculo, não escreva o resultado direto!'
where title = 'Operações Matemáticas';

-- "Calculadora Simples" - Must use variables
update public.module_exercises
set
  code_must_contain = ARRAY['largura', 'altura', 'area'],
  code_must_not_contain = ARRAY['print(40)'],
  description = 'Calcule a área de um retângulo (largura=8, altura=5) e exiba o resultado. Crie variáveis para as dimensões e para a área!'
where title = 'Calculadora Simples';

-- ============================================================================
-- Verification
-- ============================================================================

do $$
declare
  v_updated_count integer;
  rec record;
begin
  -- Count exercises with code validation
  select count(*) into v_updated_count
  from module_exercises
  where code_must_contain is not null;

  raise notice '====================================================================';
  raise notice 'CODE VALIDATION SYSTEM - VERIFICATION';
  raise notice '====================================================================';
  raise notice 'Exercises with code validation: %', v_updated_count;
  raise notice '';

  -- Show updated exercises
  raise notice 'Updated exercises:';
  raise notice '--------------------------------------------------------------------';

  for rec in (
    select
      title,
      array_length(code_must_contain, 1) as must_contain_count,
      array_length(code_must_not_contain, 1) as must_not_count
    from module_exercises
    where code_must_contain is not null
    order by title
  ) loop
    raise notice '✓ "%"', rec.title;
    raise notice '    Must contain: % patterns', coalesce(rec.must_contain_count, 0);
    raise notice '    Must NOT contain: % patterns', coalesce(rec.must_not_count, 0);
  end loop;

  raise notice '====================================================================';
end $$;

-- ============================================================================
-- Examples: How to use code validation in new exercises
-- ============================================================================

-- Example 1: Must create and use variable
-- insert into module_exercises (...)
-- values (
--   ...,
--   ARRAY['nome =', 'print(nome)'],  -- must contain
--   ARRAY['print("'),                 -- must not contain (no hardcoded strings)
--   ...
-- );

-- Example 2: Must use specific function
-- insert into module_exercises (...)
-- values (
--   ...,
--   ARRAY['def ', 'return '],        -- must define function with return
--   ARRAY[]::text[],                  -- no restrictions
--   ...
-- );

-- Example 3: Must use loop
-- insert into module_exercises (...)
-- values (
--   ...,
--   ARRAY['for ', 'in range('],      -- must use for loop with range
--   ARRAY['while '],                  -- cannot use while loop
--   ...
-- );

-- ============================================================================
-- Verification Query (Optional)
-- ============================================================================
-- See all exercises with code validation:
--
-- select
--   m.title as module,
--   me.title as exercise,
--   me.code_must_contain,
--   me.code_must_not_contain,
--   me.description
-- from module_exercises me
-- join modules m on m.id = me.module_id
-- where me.code_must_contain is not null
-- order by m.order_index, me.order_index;
