-- ============================================================================
-- Add Flexible Validation System
-- ============================================================================
--
-- This migration adds support for different validation types in exercises:
-- - exact_match: Exact string comparison (current default)
-- - regex: Regular expression pattern matching
-- - contains: Output must contain specific text
--
-- This allows exercises to be more flexible, e.g.:
-- - "Print your name" - accepts any name
-- - "Print a number between 1-10" - validates range
-- - "Print 'Hello' followed by anything" - pattern matching
-- ============================================================================

-- Add new columns to module_exercises table
alter table public.module_exercises
add column if not exists validation_type text default 'exact_match'
  check (validation_type in ('exact_match', 'regex', 'contains')),
add column if not exists validation_pattern text;

-- Add helpful comment
comment on column public.module_exercises.validation_type is
  'Type of validation: exact_match (default), regex, or contains';

comment on column public.module_exercises.validation_pattern is
  'Pattern or text for validation. For regex type, this is the regex pattern. For contains type, this is the text that must be present. For exact_match, use expected_output instead.';

-- Update existing exercises to explicitly set validation_type
update public.module_exercises
set validation_type = 'exact_match'
where validation_type is null;

-- ============================================================================
-- Fix "Mensagem Personalizada" exercise to accept any name
-- ============================================================================

update public.module_exercises
set
  validation_type = 'regex',
  validation_pattern = '^Meu nome é .+$',
  description = 'Agora exiba seu próprio nome! Crie um print() que mostre "Meu nome é [seu nome]". Substitua [seu nome] pelo seu nome verdadeiro!'
where title = 'Mensagem Personalizada';

-- ============================================================================
-- Verification
-- ============================================================================

do $$
declare
  v_updated_count integer;
begin
  select count(*) into v_updated_count
  from module_exercises
  where title = 'Mensagem Personalizada'
    and validation_type = 'regex';

  raise notice '====================================================================';
  raise notice 'FLEXIBLE VALIDATION SYSTEM - VERIFICATION';
  raise notice '====================================================================';

  if v_updated_count = 1 then
    raise notice '✓ "Mensagem Personalizada" exercise updated successfully';
    raise notice '  Validation Type: regex';
    raise notice '  Pattern: ^Meu nome é .+$';
    raise notice '  Now accepts: "Meu nome é João", "Meu nome é Maria", etc.';
  else
    raise notice '✗ Failed to update exercise';
  end if;

  raise notice '====================================================================';
end $$;

-- ============================================================================
-- Example: How to create exercises with different validation types
-- ============================================================================

-- Example 1: Exact match (default, current behavior)
-- insert into module_exercises (...)
-- values (..., 'exact_match', null, 'Hello, World!', ...);
-- Accepts only: "Hello, World!"

-- Example 2: Regex pattern matching
-- insert into module_exercises (...)
-- values (..., 'regex', '^Hello, .+!$', null, ...);
-- Accepts: "Hello, John!", "Hello, Maria!", "Hello, World!", etc.

-- Example 3: Contains specific text
-- insert into module_exercises (...)
-- values (..., 'contains', 'Python', null, ...);
-- Accepts any output that contains the word "Python"

-- ============================================================================
-- Verification Query (Optional)
-- ============================================================================
-- Check all exercises and their validation types:
--
-- select
--   m.title as module,
--   me.title as exercise,
--   me.validation_type,
--   case
--     when me.validation_type = 'exact_match' then me.expected_output
--     else me.validation_pattern
--   end as validation_rule,
--   me.description
-- from module_exercises me
-- join modules m on m.id = me.module_id
-- order by m.order_index, me.order_index;
