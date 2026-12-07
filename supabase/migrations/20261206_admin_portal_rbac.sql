-- ============================================================================
-- Bloom LPT Admin Web Portal — Role-Based Access Control (RBAC) & CMS Schema
-- Additive & safe: never deletes existing user data.
-- After running this migration, grant yourself admin access with:
--   INSERT INTO public.admin_users (email) VALUES ('your-email@gmail.com')
--   ON CONFLICT (email) DO NOTHING;
-- ============================================================================

-- 1. Admin Allowlist Table + Helper Function
CREATE TABLE IF NOT EXISTS public.admin_users (
  email text PRIMARY KEY CHECK (char_length(trim(email)) BETWEEN 5 AND 120),
  role text NOT NULL DEFAULT 'admin' CHECK (role IN ('admin', 'editor')),
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.is_bloom_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT (
    COALESCE((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin', false)
    OR EXISTS (
      SELECT 1
      FROM public.admin_users a
      WHERE lower(a.email) = lower(COALESCE(auth.jwt() ->> 'email', ''))
    )
  );
$$;

DROP POLICY IF EXISTS "admin_users_self_check" ON public.admin_users;
CREATE POLICY "admin_users_self_check"
  ON public.admin_users FOR SELECT TO authenticated
  USING (lower(email) = lower(COALESCE(auth.jwt() ->> 'email', '')) OR public.is_bloom_admin());

-- 2. Remote LPT Questions CMS Table (matches Flutter LptQuestion.fromCmsJson)
CREATE TABLE IF NOT EXISTS public.lpt_questions (
  id text PRIMARY KEY,
  subject_name text NOT NULL CHECK (subject_name IN ('profEd', 'genEd', 'specialization')),
  sub_category text NOT NULL DEFAULT 'General',
  major_tag text,
  topic text NOT NULL DEFAULT 'General',
  bloom_level text NOT NULL DEFAULT 'apply' CHECK (bloom_level IN ('remember', 'understand', 'apply', 'analyze', 'evaluate', 'create')),
  difficulty text NOT NULL DEFAULT 'moderate' CHECK (difficulty IN ('foundational', 'moderate', 'challenging')),
  tos_competency text,
  source_author text NOT NULL DEFAULT 'Bloom LPT Editorial CMS',
  review_status text NOT NULL DEFAULT 'published' CHECK (review_status IN ('draft', 'in_review', 'published', 'archived')),
  prompt text NOT NULL CHECK (char_length(trim(prompt)) >= 10),
  choices jsonb NOT NULL CHECK (jsonb_typeof(choices) = 'array' AND jsonb_array_length(choices) = 4),
  correct_index integer NOT NULL CHECK (correct_index BETWEEN 0 AND 3),
  rationale text NOT NULL CHECK (char_length(trim(rationale)) >= 5),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_lpt_questions_status_subject
  ON public.lpt_questions (review_status, subject_name);

ALTER TABLE public.lpt_questions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "lpt_questions_select_published" ON public.lpt_questions;
CREATE POLICY "lpt_questions_select_published"
  ON public.lpt_questions FOR SELECT TO authenticated
  USING (review_status = 'published' OR public.is_bloom_admin());

DROP POLICY IF EXISTS "lpt_questions_admin_insert" ON public.lpt_questions;
CREATE POLICY "lpt_questions_admin_insert"
  ON public.lpt_questions FOR INSERT TO authenticated
  WITH CHECK (public.is_bloom_admin());

DROP POLICY IF EXISTS "lpt_questions_admin_update" ON public.lpt_questions;
CREATE POLICY "lpt_questions_admin_update"
  ON public.lpt_questions FOR UPDATE TO authenticated
  USING (public.is_bloom_admin())
  WITH CHECK (public.is_bloom_admin());

DROP POLICY IF EXISTS "lpt_questions_admin_delete" ON public.lpt_questions;
CREATE POLICY "lpt_questions_admin_delete"
  ON public.lpt_questions FOR DELETE TO authenticated
  USING (public.is_bloom_admin());

-- 3. Question Reports Table, Status & Admin Resolution Policies
CREATE TABLE IF NOT EXISTS public.question_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  question_id text NOT NULL,
  reason text NOT NULL CHECK (char_length(reason) BETWEEN 3 AND 80),
  details text CHECK (details IS NULL OR char_length(details) <= 240),
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'resolved', 'dismissed')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_question_reports_question_id
  ON public.question_reports (question_id);

CREATE INDEX IF NOT EXISTS idx_question_reports_user_id
  ON public.question_reports (user_id);

ALTER TABLE public.question_reports ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.question_reports
  ADD COLUMN IF NOT EXISTS status text NOT NULL DEFAULT 'open'
  CHECK (status IN ('open', 'resolved', 'dismissed'));

DROP POLICY IF EXISTS "question_reports_insert_own" ON public.question_reports;
CREATE POLICY "question_reports_insert_own"
  ON public.question_reports FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

DROP POLICY IF EXISTS "question_reports_select_own" ON public.question_reports;
CREATE POLICY "question_reports_select_own"
  ON public.question_reports FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id OR public.is_bloom_admin());

DROP POLICY IF EXISTS "question_reports_admin_select" ON public.question_reports;
CREATE POLICY "question_reports_admin_select"
  ON public.question_reports FOR SELECT TO authenticated
  USING (public.is_bloom_admin());

DROP POLICY IF EXISTS "question_reports_admin_update" ON public.question_reports;
CREATE POLICY "question_reports_admin_update"
  ON public.question_reports FOR UPDATE TO authenticated
  USING (public.is_bloom_admin())
  WITH CHECK (public.is_bloom_admin());

DROP POLICY IF EXISTS "question_reports_admin_delete" ON public.question_reports;
CREATE POLICY "question_reports_admin_delete"
  ON public.question_reports FOR DELETE TO authenticated
  USING (public.is_bloom_admin());

-- 4. Admin Read-Only Access to Learners & Quiz Sessions
DROP POLICY IF EXISTS "user_profiles_admin_select" ON public.user_profiles;
CREATE POLICY "user_profiles_admin_select"
  ON public.user_profiles FOR SELECT TO authenticated
  USING (public.is_bloom_admin());

DROP POLICY IF EXISTS "user_quiz_sessions_admin_select" ON public.user_quiz_sessions;
CREATE POLICY "user_quiz_sessions_admin_select"
  ON public.user_quiz_sessions FOR SELECT TO authenticated
  USING (public.is_bloom_admin());

-- 5. Admin Moderation Policies for Bloom Community
DROP POLICY IF EXISTS "community_posts_admin_delete" ON public.community_posts;
CREATE POLICY "community_posts_admin_delete"
  ON public.community_posts FOR DELETE TO authenticated
  USING (public.is_bloom_admin());

DROP POLICY IF EXISTS "community_comments_admin_delete" ON public.community_comments;
CREATE POLICY "community_comments_admin_delete"
  ON public.community_comments FOR DELETE TO authenticated
  USING (public.is_bloom_admin());

DROP POLICY IF EXISTS "community_reports_admin_select" ON public.community_reports;
CREATE POLICY "community_reports_admin_select"
  ON public.community_reports FOR SELECT TO authenticated
  USING (public.is_bloom_admin());

DROP POLICY IF EXISTS "community_reports_admin_delete" ON public.community_reports;
CREATE POLICY "community_reports_admin_delete"
  ON public.community_reports FOR DELETE TO authenticated
  USING (public.is_bloom_admin());
