-- ============================================================================
-- Daisies & Drills: Bloom LPT — Production RLS & Database Security Hardening
-- Idempotent migration: safe to run in Supabase SQL Editor to enforce and
-- verify least-privilege Row-Level Security across all public tables.
-- ============================================================================

-- 1. Enforce Row-Level Security on EVERY table in the public schema
ALTER TABLE IF EXISTS public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.user_quiz_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.user_question_states ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.user_module_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.user_quiz_attempt_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.lpt_questions ENABLE ROW LEVEL SECURITY;

-- 2. Revoke blanket anon privileges on private user tables
REVOKE ALL ON public.user_profiles FROM anon;
REVOKE ALL ON public.user_quiz_sessions FROM anon;
REVOKE ALL ON public.user_question_states FROM anon;
REVOKE ALL ON public.user_module_progress FROM anon;
REVOKE ALL ON public.user_quiz_attempt_stats FROM anon;
REVOKE INSERT, UPDATE, DELETE ON public.lpt_questions FROM anon;

-- 3. Explicit least-privilege policies for user-owned tables
--    Uses (select auth.uid()) for initPlan caching and strict ownership checks.

-- 3a. public.user_profiles
DROP POLICY IF EXISTS "user_profiles_select_own" ON public.user_profiles;
DROP POLICY IF EXISTS "user_profiles_insert_own" ON public.user_profiles;
DROP POLICY IF EXISTS "user_profiles_update_own" ON public.user_profiles;
DROP POLICY IF EXISTS "user_profiles_delete_own" ON public.user_profiles;

CREATE POLICY "user_profiles_select_own"
  ON public.user_profiles FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_profiles_insert_own"
  ON public.user_profiles FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_profiles_update_own"
  ON public.user_profiles FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_profiles_delete_own"
  ON public.user_profiles FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = user_id);

-- Prevent ownership reassignment on UPDATE via hardened SECURITY DEFINER trigger
CREATE OR REPLACE FUNCTION public.prevent_profile_user_id_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NEW.user_id IS DISTINCT FROM OLD.user_id THEN
    RAISE EXCEPTION 'Modifying user_id on user_profiles is not permitted';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_prevent_profile_user_id_change ON public.user_profiles;
CREATE TRIGGER trg_prevent_profile_user_id_change
  BEFORE UPDATE ON public.user_profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.prevent_profile_user_id_change();

-- 3b. public.user_quiz_sessions
DROP POLICY IF EXISTS "user_quiz_sessions_select_own" ON public.user_quiz_sessions;
DROP POLICY IF EXISTS "user_quiz_sessions_insert_own" ON public.user_quiz_sessions;
DROP POLICY IF EXISTS "user_quiz_sessions_update_own" ON public.user_quiz_sessions;
DROP POLICY IF EXISTS "user_quiz_sessions_delete_own" ON public.user_quiz_sessions;

CREATE POLICY "user_quiz_sessions_select_own"
  ON public.user_quiz_sessions FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_quiz_sessions_insert_own"
  ON public.user_quiz_sessions FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_quiz_sessions_update_own"
  ON public.user_quiz_sessions FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_quiz_sessions_delete_own"
  ON public.user_quiz_sessions FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = user_id);

-- 3c. public.user_question_states
DROP POLICY IF EXISTS "user_question_states_select_own" ON public.user_question_states;
DROP POLICY IF EXISTS "user_question_states_insert_own" ON public.user_question_states;
DROP POLICY IF EXISTS "user_question_states_update_own" ON public.user_question_states;
DROP POLICY IF EXISTS "user_question_states_delete_own" ON public.user_question_states;

CREATE POLICY "user_question_states_select_own"
  ON public.user_question_states FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_question_states_insert_own"
  ON public.user_question_states FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_question_states_update_own"
  ON public.user_question_states FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_question_states_delete_own"
  ON public.user_question_states FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = user_id);

-- 3d. public.user_module_progress
DROP POLICY IF EXISTS "user_module_progress_select_own" ON public.user_module_progress;
DROP POLICY IF EXISTS "user_module_progress_insert_own" ON public.user_module_progress;
DROP POLICY IF EXISTS "user_module_progress_update_own" ON public.user_module_progress;
DROP POLICY IF EXISTS "user_module_progress_delete_own" ON public.user_module_progress;

CREATE POLICY "user_module_progress_select_own"
  ON public.user_module_progress FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_module_progress_insert_own"
  ON public.user_module_progress FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_module_progress_update_own"
  ON public.user_module_progress FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_module_progress_delete_own"
  ON public.user_module_progress FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = user_id);

-- 3e. public.user_quiz_attempt_stats
DROP POLICY IF EXISTS "user_quiz_attempt_stats_select_own" ON public.user_quiz_attempt_stats;
DROP POLICY IF EXISTS "user_quiz_attempt_stats_insert_own" ON public.user_quiz_attempt_stats;
DROP POLICY IF EXISTS "user_quiz_attempt_stats_update_own" ON public.user_quiz_attempt_stats;
DROP POLICY IF EXISTS "user_quiz_attempt_stats_delete_own" ON public.user_quiz_attempt_stats;

CREATE POLICY "user_quiz_attempt_stats_select_own"
  ON public.user_quiz_attempt_stats FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_quiz_attempt_stats_insert_own"
  ON public.user_quiz_attempt_stats FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_quiz_attempt_stats_update_own"
  ON public.user_quiz_attempt_stats FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "user_quiz_attempt_stats_delete_own"
  ON public.user_quiz_attempt_stats FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = user_id);

-- 4. public.lpt_questions (CMS reference bank: read published only, admin-only writes)
DROP POLICY IF EXISTS "lpt_questions_select_published" ON public.lpt_questions;
DROP POLICY IF EXISTS "lpt_questions_admin_insert" ON public.lpt_questions;
DROP POLICY IF EXISTS "lpt_questions_admin_update" ON public.lpt_questions;
DROP POLICY IF EXISTS "lpt_questions_admin_delete" ON public.lpt_questions;

CREATE POLICY "lpt_questions_select_published"
  ON public.lpt_questions FOR SELECT TO authenticated
  USING (
    review_status = 'published'
    OR (SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
  );

CREATE POLICY "lpt_questions_admin_insert"
  ON public.lpt_questions FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

CREATE POLICY "lpt_questions_admin_update"
  ON public.lpt_questions FOR UPDATE TO authenticated
  USING ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  WITH CHECK ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

CREATE POLICY "lpt_questions_admin_delete"
  ON public.lpt_questions FOR DELETE TO authenticated
  USING ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- 5. Verification queries (optional: run after applying to confirm zero gaps)
-- SELECT tablename, rowsecurity FROM pg_tables WHERE schemaname = 'public';
-- SELECT tablename, policyname, cmd, roles, qual, with_check FROM pg_policies WHERE schemaname = 'public';
