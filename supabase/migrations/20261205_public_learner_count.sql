-- ============================================================================
-- Daisies & Drills: Bloom LPT — Safe Public Learner Count RPC
-- Returns ONLY the integer count of registered accounts for the AuthScreen
-- floral pill badge ("N teachers drilling") without exposing any PII or
-- granting anon SELECT access to user tables.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_total_learner_count()
RETURNS bigint
LANGUAGE sql
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT COUNT(*)::bigint FROM auth.users;
$$;

REVOKE ALL ON FUNCTION public.get_total_learner_count() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_total_learner_count() TO anon, authenticated;
