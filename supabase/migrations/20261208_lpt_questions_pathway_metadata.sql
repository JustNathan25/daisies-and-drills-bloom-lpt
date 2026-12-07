-- Additive, backward-compatible pathway & blueprint metadata columns for public.lpt_questions.
-- Existing 502 questions remain untouched; blueprint_version stays NULL until formally verified
-- by a qualified teacher educator / LET subject-matter reviewer.

ALTER TABLE public.lpt_questions
  ADD COLUMN IF NOT EXISTS pathway_id text[],
  ADD COLUMN IF NOT EXISTS exam_level text CHECK (exam_level IS NULL OR exam_level IN ('elementary', 'secondary', 'shared')),
  ADD COLUMN IF NOT EXISTS blueprint_version text,
  ADD COLUMN IF NOT EXISTS curriculum_version text CHECK (curriculum_version IS NULL OR curriculum_version IN ('current', 'old'));

COMMENT ON COLUMN public.lpt_questions.pathway_id IS 'Optional list of PRC LET pathway IDs supported by this item (e.g., bsed_current_english, btled_current_he, btvted, shared_core).';
COMMENT ON COLUMN public.lpt_questions.exam_level IS 'Applicable LET level: elementary, secondary, or shared.';
COMMENT ON COLUMN public.lpt_questions.blueprint_version IS 'Official PRC blueprint version once educationally validated (NULL when pending subject-matter validation).';
COMMENT ON COLUMN public.lpt_questions.curriculum_version IS 'Curriculum version when applicable: current, old, or NULL when curriculum-neutral.';
