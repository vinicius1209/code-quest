-- ============================================================================
-- Reset User Progress Script
-- ============================================================================
--
-- This script resets ALL progress for a specific user, including:
-- - Exercise progress (user_exercise_progress)
-- - Module progress (user_progress)
-- - Unlocked achievements (user_achievements)
-- - XP and level (users table)
--
-- IMPORTANT: This action cannot be undone after COMMIT!
-- Use with caution in production environments.
--
-- Usage:
-- 1. Replace 'user@example.com' with the actual user email
-- 2. Review the PRE-RESET verification output
-- 3. Execute the script
-- 4. To undo, run ROLLBACK; before the transaction commits
-- ============================================================================

-- Start transaction for safety
begin;

-- ============================================================================
-- CONFIGURATION: Set the user email or ID here
-- ============================================================================
do $$
declare
  -- CHANGE THIS to the user you want to reset
  v_user_email text := 'user@example.com'; -- Change this!
  -- Alternatively, use user ID directly:
  -- v_user_id uuid := 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx';

  v_user_id uuid;
  v_username text;
  v_current_xp integer;
  v_current_level integer;
  v_exercise_count integer;
  v_module_count integer;
  v_achievement_count integer;
begin
  -- ============================================================================
  -- STEP 1: Find the user
  -- ============================================================================
  select u.id, u.username, u.xp, u.level
  into v_user_id, v_username, v_current_xp, v_current_level
  from users u
  join auth.users au on au.id = u.id
  where au.email = v_user_email;

  if v_user_id is null then
    raise exception 'User not found with email: %', v_user_email;
  end if;

  -- ============================================================================
  -- STEP 2: PRE-RESET VERIFICATION
  -- ============================================================================
  -- Count current progress
  select count(*) into v_exercise_count
  from user_exercise_progress
  where user_id = v_user_id;

  select count(*) into v_module_count
  from user_progress
  where user_id = v_user_id;

  select count(*) into v_achievement_count
  from user_achievements
  where user_id = v_user_id;

  raise notice '====================================================================';
  raise notice 'PRE-RESET STATE';
  raise notice '====================================================================';
  raise notice 'User ID: %', v_user_id;
  raise notice 'Username: %', v_username;
  raise notice 'Email: %', v_user_email;
  raise notice 'Current XP: %', v_current_xp;
  raise notice 'Current Level: %', v_current_level;
  raise notice '--------------------------------------------------------------------';
  raise notice 'Completed Exercises: %', v_exercise_count;
  raise notice 'Module Progress Records: %', v_module_count;
  raise notice 'Unlocked Achievements: %', v_achievement_count;
  raise notice '====================================================================';
  raise notice '';

  -- ============================================================================
  -- STEP 3: DELETE ALL PROGRESS
  -- ============================================================================
  raise notice 'Starting progress reset...';
  raise notice '';

  -- Delete exercise progress
  delete from user_exercise_progress where user_id = v_user_id;
  get diagnostics v_exercise_count = row_count;
  raise notice '✓ Deleted % exercise progress records', v_exercise_count;

  -- Delete module progress
  delete from user_progress where user_id = v_user_id;
  get diagnostics v_module_count = row_count;
  raise notice '✓ Deleted % module progress records', v_module_count;

  -- Delete achievements
  delete from user_achievements where user_id = v_user_id;
  get diagnostics v_achievement_count = row_count;
  raise notice '✓ Deleted % achievement records', v_achievement_count;

  -- Reset user XP and level
  update users
  set xp = 0, level = 1
  where id = v_user_id;
  raise notice '✓ Reset user XP to 0 and level to 1';

  raise notice '';

  -- ============================================================================
  -- STEP 4: POST-RESET VERIFICATION
  -- ============================================================================
  -- Verify everything is clean
  select count(*) into v_exercise_count
  from user_exercise_progress
  where user_id = v_user_id;

  select count(*) into v_module_count
  from user_progress
  where user_id = v_user_id;

  select count(*) into v_achievement_count
  from user_achievements
  where user_id = v_user_id;

  select xp, level into v_current_xp, v_current_level
  from users
  where id = v_user_id;

  raise notice '====================================================================';
  raise notice 'POST-RESET VERIFICATION';
  raise notice '====================================================================';
  raise notice 'User ID: %', v_user_id;
  raise notice 'Username: %', v_username;
  raise notice 'Current XP: %', v_current_xp;
  raise notice 'Current Level: %', v_current_level;
  raise notice '--------------------------------------------------------------------';
  raise notice 'Exercise Progress: %', v_exercise_count;
  raise notice 'Module Progress: %', v_module_count;
  raise notice 'Unlocked Achievements: %', v_achievement_count;
  raise notice '====================================================================';

  if v_exercise_count = 0 and v_module_count = 0 and v_achievement_count = 0
     and v_current_xp = 0 and v_current_level = 1 then
    raise notice 'SUCCESS: User progress completely reset! ✓';
  else
    raise notice 'WARNING: Some data may not have been reset! ✗';
  end if;
  raise notice '====================================================================';
end $$;

-- ============================================================================
-- COMMIT OR ROLLBACK
-- ============================================================================
-- OPTION 1: Commit the changes (make them permanent)
commit;

-- OPTION 2: Rollback (undo everything) - comment commit above and uncomment below
-- rollback;

-- ============================================================================
-- ALTERNATIVE: Reset by User ID (if you know it)
-- ============================================================================
-- Uncomment and modify this block if you prefer to reset by user ID directly:
--
-- do $$
-- declare
--   v_user_id uuid := 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx'; -- Change this!
-- begin
--   delete from user_exercise_progress where user_id = v_user_id;
--   delete from user_progress where user_id = v_user_id;
--   delete from user_achievements where user_id = v_user_id;
--   update users set xp = 0, level = 1 where id = v_user_id;
--
--   raise notice 'User % progress reset!', v_user_id;
-- end $$;

-- ============================================================================
-- VERIFICATION QUERIES (Optional - Run after reset)
-- ============================================================================
-- Check user current state:
--
-- select
--   u.id,
--   u.username,
--   au.email,
--   u.xp,
--   u.level,
--   u.created_at,
--   (select count(*) from user_exercise_progress where user_id = u.id) as exercises_completed,
--   (select count(*) from user_progress where user_id = u.id) as modules_progress,
--   (select count(*) from user_achievements where user_id = u.id) as achievements_unlocked
-- from users u
-- join auth.users au on au.id = u.id
-- where au.email = 'user@example.com';

-- ============================================================================
-- BULK RESET: Reset ALL test users (DANGEROUS!)
-- ============================================================================
-- Only use this in development/testing environments!
-- This will reset ALL users whose email contains 'test' or starts with 'demo'
--
-- DO NOT RUN IN PRODUCTION WITHOUT EXTREME CAUTION!
--
-- do $$
-- begin
--   delete from user_exercise_progress
--   where user_id in (
--     select u.id from users u
--     join auth.users au on au.id = u.id
--     where au.email like '%test%' or au.email like 'demo%'
--   );
--
--   delete from user_progress
--   where user_id in (
--     select u.id from users u
--     join auth.users au on au.id = u.id
--     where au.email like '%test%' or au.email like 'demo%'
--   );
--
--   delete from user_achievements
--   where user_id in (
--     select u.id from users u
--     join auth.users au on au.id = u.id
--     where au.email like '%test%' or au.email like 'demo%'
--   );
--
--   update users
--   set xp = 0, level = 1
--   where id in (
--     select u.id from users u
--     join auth.users au on au.id = u.id
--     where au.email like '%test%' or au.email like 'demo%'
--   );
--
--   raise notice 'All test users have been reset!';
-- end $$;
