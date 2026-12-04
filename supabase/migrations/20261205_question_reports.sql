-- ============================================================================
-- Daisies & Drills: Bloom LPT — In-App Question Quality Reports
-- Allows authenticated learners to flag typos, ambiguous answer keys, or
-- outdated DepEd/PRC policy items without exposing other users' reports.
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.question_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  question_id text NOT NULL,
  reason text NOT NULL CHECK (char_length(reason) BETWEEN 3 AND 80),
  details text CHECK (details IS NULL OR char_length(details) <= 240),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_question_reports_question_id
  ON public.question_reports (question_id);

CREATE INDEX IF NOT EXISTS idx_question_reports_user_id
  ON public.question_reports (user_id);

ALTER TABLE public.question_reports ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.question_reports FROM anon;

DROP POLICY IF EXISTS "question_reports_insert_own" ON public.question_reports;
DROP POLICY IF EXISTS "question_reports_select_own" ON public.question_reports;

CREATE POLICY "question_reports_insert_own"
  ON public.question_reports FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "question_reports_select_own"
  ON public.question_reports FOR SELECT TO authenticated
  USING (
    (SELECT auth.uid()) = user_id
    OR (SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
  );
