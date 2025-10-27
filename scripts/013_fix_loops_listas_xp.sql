-- ============================================================================
-- Fix XP for Loops and Listas modules to match declared module totals
-- ============================================================================
--
-- Issue: Module declared XP (xp_reward) doesn't match sum of exercise XP
--
-- Module 4 (Loops): Declares 125 XP but exercises sum to 115 XP (missing 10 XP)
-- Module 5 (Listas): Declares 175 XP but exercises sum to 130 XP (missing 45 XP)
--
-- This script distributes the missing XP across exercises to ensure consistency
-- ============================================================================

-- Begin transaction for safety (can rollback if needed)
begin;

-- ============================================================================
-- PRE-EXECUTION VERIFICATION
-- ============================================================================
do $$
declare
  v_loops_total integer;
  v_listas_total integer;
  v_loops_module_xp integer;
  v_listas_module_xp integer;
begin
  -- Get current exercise totals
  select coalesce(sum(me.xp_reward), 0) into v_loops_total
  from module_exercises me
  join modules m on m.id = me.module_id
  where m.title = 'Loops e Repetição';

  select coalesce(sum(me.xp_reward), 0) into v_listas_total
  from module_exercises me
  join modules m on m.id = me.module_id
  where m.title = 'Listas e Coleções';

  -- Get module declared XP
  select xp_reward into v_loops_module_xp
  from modules
  where title = 'Loops e Repetição';

  select xp_reward into v_listas_module_xp
  from modules
  where title = 'Listas e Coleções';

  raise notice '====================================================================';
  raise notice 'PRE-EXECUTION STATE:';
  raise notice '====================================================================';
  raise notice 'Module: Loops e Repetição';
  raise notice '  - Declared XP: %', v_loops_module_xp;
  raise notice '  - Exercises Total: %', v_loops_total;
  raise notice '  - Difference: % XP', v_loops_module_xp - v_loops_total;
  raise notice '';
  raise notice 'Module: Listas e Coleções';
  raise notice '  - Declared XP: %', v_listas_module_xp;
  raise notice '  - Exercises Total: %', v_listas_total;
  raise notice '  - Difference: % XP', v_listas_module_xp - v_listas_total;
  raise notice '====================================================================';
  raise notice '';
end $$;

-- ============================================================================
-- MODULE 4: LOOPS (+10 XP total)
-- ============================================================================
-- Distribute missing 10 XP as: +4, +3, +3

do $$
declare
  v_updated_count integer;
begin
  raise notice 'Updating Módulo 4: Loops e Repetição';
  raise notice '--------------------------------------------------------------------';

  -- Exercise 1: Contando até 3 (30 → 34 XP)
  update public.module_exercises
  set xp_reward = 34
  where title = 'Contando até 3'
    and xp_reward = 30;

  get diagnostics v_updated_count = row_count;
  raise notice '  ✓ "Contando até 3": % → 34 XP (% row updated)', 30, v_updated_count;

  -- Exercise 2: Contando de 1 a 5 (40 → 43 XP)
  update public.module_exercises
  set xp_reward = 43
  where title = 'Contando de 1 a 5'
    and xp_reward = 40;

  get diagnostics v_updated_count = row_count;
  raise notice '  ✓ "Contando de 1 a 5": % → 43 XP (% row updated)', 40, v_updated_count;

  -- Exercise 3: Tabuada do 2 (45 → 48 XP)
  update public.module_exercises
  set xp_reward = 48
  where title = 'Tabuada do 2'
    and xp_reward = 45;

  get diagnostics v_updated_count = row_count;
  raise notice '  ✓ "Tabuada do 2": % → 48 XP (% row updated)', 45, v_updated_count;

  raise notice '  New Total: 34 + 43 + 48 = 125 XP ✓';
  raise notice '';
end $$;

-- ============================================================================
-- MODULE 5: LISTAS (+45 XP total)
-- ============================================================================
-- Distribute missing 45 XP as: +15, +15, +15

do $$
declare
  v_updated_count integer;
begin
  raise notice 'Updating Módulo 5: Listas e Coleções';
  raise notice '--------------------------------------------------------------------';

  -- Exercise 1: Criando uma Lista (35 → 50 XP)
  update public.module_exercises
  set xp_reward = 50
  where title = 'Criando uma Lista'
    and xp_reward = 35;

  get diagnostics v_updated_count = row_count;
  raise notice '  ✓ "Criando uma Lista": % → 50 XP (% row updated)', 35, v_updated_count;

  -- Exercise 2: Primeiro e Último (45 → 60 XP)
  update public.module_exercises
  set xp_reward = 60
  where title = 'Primeiro e Último'
    and xp_reward = 45;

  get diagnostics v_updated_count = row_count;
  raise notice '  ✓ "Primeiro e Último": % → 60 XP (% row updated)', 45, v_updated_count;

  -- Exercise 3: Iterando numa Lista (50 → 65 XP)
  update public.module_exercises
  set xp_reward = 65
  where title = 'Iterando numa Lista'
    and xp_reward = 50;

  get diagnostics v_updated_count = row_count;
  raise notice '  ✓ "Iterando numa Lista": % → 65 XP (% row updated)', 50, v_updated_count;

  raise notice '  New Total: 50 + 60 + 65 = 175 XP ✓';
  raise notice '';
end $$;

-- ============================================================================
-- POST-EXECUTION VERIFICATION
-- ============================================================================
do $$
declare
  v_loops_total integer;
  v_listas_total integer;
  v_loops_module_xp integer;
  v_listas_module_xp integer;
  v_loops_diff integer;
  v_listas_diff integer;
begin
  -- Get updated exercise totals
  select coalesce(sum(me.xp_reward), 0) into v_loops_total
  from module_exercises me
  join modules m on m.id = me.module_id
  where m.title = 'Loops e Repetição';

  select coalesce(sum(me.xp_reward), 0) into v_listas_total
  from module_exercises me
  join modules m on m.id = me.module_id
  where m.title = 'Listas e Coleções';

  -- Get module declared XP
  select xp_reward into v_loops_module_xp
  from modules
  where title = 'Loops e Repetição';

  select xp_reward into v_listas_module_xp
  from modules
  where title = 'Listas e Coleções';

  v_loops_diff := v_loops_module_xp - v_loops_total;
  v_listas_diff := v_listas_module_xp - v_listas_total;

  raise notice '====================================================================';
  raise notice 'POST-EXECUTION VERIFICATION:';
  raise notice '====================================================================';
  raise notice 'Module: Loops e Repetição';
  raise notice '  - Declared XP: %', v_loops_module_xp;
  raise notice '  - Exercises Total: %', v_loops_total;
  raise notice '  - Difference: % XP %', v_loops_diff, case when v_loops_diff = 0 then '✓' else '✗' end;
  raise notice '';
  raise notice 'Module: Listas e Coleções';
  raise notice '  - Declared XP: %', v_listas_module_xp;
  raise notice '  - Exercises Total: %', v_listas_total;
  raise notice '  - Difference: % XP %', v_listas_diff, case when v_listas_diff = 0 then '✓' else '✗' end;
  raise notice '====================================================================';

  if v_loops_diff = 0 and v_listas_diff = 0 then
    raise notice 'SUCCESS: All XP totals are now aligned! ✓';
  else
    raise notice 'WARNING: XP totals still have differences! ✗';
  end if;
  raise notice '====================================================================';
end $$;

-- Commit the transaction (comment this line and run ROLLBACK; if you want to test first)
commit;

-- ============================================================================
-- OPTIONAL: Manual verification query
-- ============================================================================
-- Uncomment to run manual verification:
--
-- select
--   m.title as module,
--   m.xp_reward as declared_xp,
--   coalesce(sum(me.xp_reward), 0) as exercises_total_xp,
--   m.xp_reward - coalesce(sum(me.xp_reward), 0) as difference,
--   case
--     when m.xp_reward - coalesce(sum(me.xp_reward), 0) = 0 then '✓ OK'
--     else '✗ MISMATCH'
--   end as status
-- from modules m
-- left join module_exercises me on me.module_id = m.id
-- where m.title in ('Loops e Repetição', 'Listas e Coleções')
-- group by m.id, m.title, m.xp_reward
-- order by m.order_index;

-- ============================================================================
-- ROLLBACK INSTRUCTIONS (if needed)
-- ============================================================================
-- If you need to rollback these changes, run:
--
-- begin;
-- update public.module_exercises set xp_reward = 30 where title = 'Contando até 3';
-- update public.module_exercises set xp_reward = 40 where title = 'Contando de 1 a 5';
-- update public.module_exercises set xp_reward = 45 where title = 'Tabuada do 2';
-- update public.module_exercises set xp_reward = 35 where title = 'Criando uma Lista';
-- update public.module_exercises set xp_reward = 45 where title = 'Primeiro e Último';
-- update public.module_exercises set xp_reward = 50 where title = 'Iterando numa Lista';
-- commit;
