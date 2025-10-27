-- ============================================================================
-- Delete User Completely Script
-- ============================================================================
--
-- This script PERMANENTLY DELETES a user and all associated data:
-- - Exercise progress (user_exercise_progress)
-- - Module progress (user_progress)
-- - Unlocked achievements (user_achievements)
-- - User profile (users table)
-- - Authentication record (auth.users)
--
-- ⚠️ WARNING: THIS CANNOT BE UNDONE AFTER COMMIT! ⚠️
-- Use ONLY for:
-- - Removing test accounts
-- - Honoring user deletion requests (GDPR compliance)
-- - Cleaning up development databases
--
-- DO NOT use this in production without proper authorization!
--
-- Usage:
-- 1. Replace 'user@example.com' with the actual user email
-- 2. Review the PRE-DELETE verification output carefully
-- 3. Execute the script
-- 4. To undo, run ROLLBACK; before the transaction commits
-- ============================================================================

-- Start transaction for safety
begin;

-- ============================================================================
-- CONFIGURATION: Set the user email here
-- ============================================================================
do $$
declare
  -- ⚠️ CHANGE THIS to the user you want to DELETE
  v_user_email text := 'user@example.com'; -- Change this!

  v_user_id uuid;
  v_username text;
  v_current_xp integer;
  v_current_level integer;
  v_exercise_count integer;
  v_module_count integer;
  v_achievement_count integer;
  v_created_at timestamp;
begin
  -- ============================================================================
  -- STEP 1: Find the user
  -- ============================================================================
  select u.id, u.username, u.xp, u.level, u.created_at
  into v_user_id, v_username, v_current_xp, v_current_level, v_created_at
  from users u
  join auth.users au on au.id = u.id
  where au.email = v_user_email;

  if v_user_id is null then
    raise exception 'User not found with email: %', v_user_email;
  end if;

  -- ============================================================================
  -- STEP 2: PRE-DELETE VERIFICATION
  -- ============================================================================
  -- Count current data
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
  raise notice '⚠️  PRE-DELETE VERIFICATION - USER WILL BE PERMANENTLY DELETED ⚠️';
  raise notice '====================================================================';
  raise notice 'User ID: %', v_user_id;
  raise notice 'Username: %', v_username;
  raise notice 'Email: %', v_user_email;
  raise notice 'Account Created: %', v_created_at;
  raise notice '--------------------------------------------------------------------';
  raise notice 'Current XP: %', v_current_xp;
  raise notice 'Current Level: %', v_current_level;
  raise notice 'Completed Exercises: %', v_exercise_count;
  raise notice 'Module Progress Records: %', v_module_count;
  raise notice 'Unlocked Achievements: %', v_achievement_count;
  raise notice '====================================================================';
  raise notice 'THIS USER AND ALL DATA WILL BE PERMANENTLY DELETED!';
  raise notice '====================================================================';
  raise notice '';

  -- ============================================================================
  -- STEP 3: DELETE ALL USER DATA (CASCADE)
  -- ============================================================================
  raise notice 'Starting user deletion...';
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

  -- Delete user profile
  delete from users where id = v_user_id;
  raise notice '✓ Deleted user profile';

  -- Delete auth user (Supabase auth)
  delete from auth.users where id = v_user_id;
  raise notice '✓ Deleted authentication record';

  raise notice '';

  -- ============================================================================
  -- STEP 4: POST-DELETE VERIFICATION
  -- ============================================================================
  -- Verify everything is deleted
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
  raise notice 'POST-DELETE VERIFICATION';
  raise notice '====================================================================';
  raise notice 'Remaining Exercise Progress: %', v_exercise_count;
  raise notice 'Remaining Module Progress: %', v_module_count;
  raise notice 'Remaining Achievements: %', v_achievement_count;
  raise notice '====================================================================';

  if v_exercise_count = 0 and v_module_count = 0 and v_achievement_count = 0 then
    raise notice 'SUCCESS: User completely deleted! ✓';
    raise notice 'User: % (%)', v_username, v_user_email;
  else
    raise notice 'WARNING: Some data may not have been deleted! ✗';
  end if;
  raise notice '====================================================================';
end $$;

-- ============================================================================
-- COMMIT OR ROLLBACK
-- ============================================================================
-- ⚠️ OPTION 1: Commit the changes (PERMANENTLY DELETE THE USER)
-- Uncomment the line below only after verifying the output above
-- commit;

-- OPTION 2: Rollback (undo everything - RECOMMENDED for first run)
rollback;

-- ============================================================================
-- SAFE ALTERNATIVE: List users before deleting
-- ============================================================================
-- Run this query first to see all users and verify the email:
--
-- select
--   u.id,
--   u.username,
--   au.email,
--   u.xp,
--   u.level,
--   u.created_at,
--   (select count(*) from user_exercise_progress where user_id = u.id) as exercises,
--   (select count(*) from user_progress where user_id = u.id) as modules,
--   (select count(*) from user_achievements where user_id = u.id) as achievements
-- from users u
-- join auth.users au on au.id = u.id
-- order by u.created_at desc;

-- ============================================================================
-- BULK DELETE: Delete ALL test users (EXTREMELY DANGEROUS!)
-- ============================================================================
-- Only use this in development/testing environments!
-- This will DELETE ALL users whose email contains 'test' or starts with 'demo'
--
-- ⚠️⚠️⚠️ NEVER RUN IN PRODUCTION! ⚠️⚠️⚠️
--
-- do $$
-- declare
--   v_deleted_count integer;
-- begin
--   -- Delete test user data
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
--   delete from users
--   where id in (
--     select u.id from users u
--     join auth.users au on au.id = u.id
--     where au.email like '%test%' or au.email like 'demo%'
--   );
--
--   delete from auth.users
--   where email like '%test%' or email like 'demo%';
--
--   get diagnostics v_deleted_count = row_count;
--
--   raise notice 'Deleted % test user accounts completely!', v_deleted_count;
-- end $$;
