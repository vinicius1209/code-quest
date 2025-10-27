-- ============================================================================
-- Add achievement for Functions and Methods module
-- ============================================================================
--
-- After completing the Functions module (Module 6), users will have:
-- - Module 1: 50 XP
-- - Module 2: 75 XP (total: 125 XP)
-- - Module 3: 100 XP (total: 225 XP)
-- - Module 4: 125 XP (total: 350 XP) - after fix
-- - Module 5: 175 XP (total: 525 XP) - after fix
-- - Module 6: 200 XP (total: 725 XP) - Level 8
--
-- This achievement unlocks at 700 XP (start of Level 8)
-- ============================================================================

insert into public.achievements (name, description, icon, xp_required) values
(
  'Arquiteto de Código',
  'Domine funções e organize seu código como um profissional',
  '🏗️',
  700
);

-- ============================================================================
-- VERIFICATION: Check all achievements
-- ============================================================================
-- Run this query after executing the script to verify:
--
-- select
--   name,
--   description,
--   icon,
--   xp_required,
--   floor(xp_required / 100) + 1 as unlocks_at_level,
--   created_at
-- from achievements
-- order by xp_required asc;
--
-- Expected achievements after this script:
-- 1. Primeiro Código Rodando! - 50 XP (Level 1)
-- 2. Pensador Lógico - 150 XP (Level 2)
-- 3. Loop Master - 275 XP (Level 3)
-- 4. Colecionador de Dados - 425 XP (Level 5)
-- 5. Iniciante Dedicado - 500 XP (Level 6) [Note: Originally for Level 5, needs fix]
-- 6. Arquiteto de Código - 700 XP (Level 8) [NEW]
