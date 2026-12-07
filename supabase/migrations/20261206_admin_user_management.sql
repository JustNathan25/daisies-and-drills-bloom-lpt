-- ============================================================================
-- Bloom LPT Admin Portal — Secure User Management & Moderation RPCs
-- Supports: List Users, Edit Profile, Grant/Revoke Admin, Temporary Suspend
-- (presets or custom days/hours), Permanent Ban, Unban/Unsuspend, and
-- Permanent Account Deletion (cascades all user data).
-- Strictly guarded by `public.is_bloom_admin()`.
-- ============================================================================

-- Add optional ban_reason column to user_profiles so suspended/banned users
-- and admins can see the exact moderation reason.
ALTER TABLE public.user_profiles
  ADD COLUMN IF NOT EXISTS ban_reason text;

-- 1. List all registered auth users merged with their Bloom LPT profile,
--    admin role, and live ban/suspension status.
DROP FUNCTION IF EXISTS public.admin_list_users();
CREATE OR REPLACE FUNCTION public.admin_list_users()
RETURNS TABLE (
  user_id uuid,
  email text,
  email_confirmed boolean,
  created_at timestamptz,
  last_sign_in_at timestamptz,
  banned_until timestamptz,
  ban_reason text,
  learner_name text,
  lpt_level text,
  major text,
  streak_days integer,
  drills_completed integer,
  daily_question_goal integer,
  survey_completed boolean,
  is_admin boolean,
  admin_role text
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
BEGIN
  IF NOT public.is_bloom_admin() THEN
    RAISE EXCEPTION 'Forbidden: admin access required';
  END IF;

  RETURN QUERY
  SELECT
    u.id AS user_id,
    u.email::text AS email,
    (u.email_confirmed_at IS NOT NULL) AS email_confirmed,
    u.created_at,
    u.last_sign_in_at,
    u.banned_until,
    p.ban_reason::text AS ban_reason,
    COALESCE(p.learner_name, u.raw_user_meta_data ->> 'full_name', 'Future Teacher')::text AS learner_name,
    COALESCE(p.lpt_level, 'secondary')::text AS lpt_level,
    COALESCE(p.major, 'General')::text AS major,
    COALESCE(p.streak_days, 0) AS streak_days,
    COALESCE(p.drills_completed, 0) AS drills_completed,
    COALESCE(p.daily_question_goal, 15) AS daily_question_goal,
    COALESCE(p.survey_completed, false) AS survey_completed,
    (a.email IS NOT NULL OR COALESCE((u.raw_app_meta_data ->> 'role') = 'admin', false)) AS is_admin,
    COALESCE(a.role, CASE WHEN (u.raw_app_meta_data ->> 'role') = 'admin' THEN 'admin' ELSE 'learner' END)::text AS admin_role
  FROM auth.users u
  LEFT JOIN public.user_profiles p ON p.user_id = u.id
  LEFT JOIN public.admin_users a ON lower(a.email) = lower(u.email)
  ORDER BY COALESCE(u.last_sign_in_at, u.created_at) DESC
  LIMIT 500;
END;
$$;

REVOKE ALL ON FUNCTION public.admin_list_users() FROM public, anon;
GRANT EXECUTE ON FUNCTION public.admin_list_users() TO authenticated;

-- 2. Update a learner's profile fields from the Admin Portal
CREATE OR REPLACE FUNCTION public.admin_update_learner(
  target_user_id uuid,
  new_learner_name text,
  new_lpt_level text,
  new_major text,
  new_daily_goal integer,
  new_survey_completed boolean
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_bloom_admin() THEN
    RAISE EXCEPTION 'Forbidden: admin access required';
  END IF;

  INSERT INTO public.user_profiles (
    user_id,
    learner_name,
    lpt_level,
    major,
    daily_question_goal,
    survey_completed,
    updated_at
  )
  VALUES (
    target_user_id,
    COALESCE(NULLIF(trim(new_learner_name), ''), 'Future Teacher'),
    CASE WHEN new_lpt_level IN ('elementary', 'secondary') THEN new_lpt_level ELSE 'secondary' END,
    COALESCE(NULLIF(trim(new_major), ''), 'General'),
    GREATEST(5, LEAST(100, COALESCE(new_daily_goal, 15))),
    COALESCE(new_survey_completed, false),
    now()
  )
  ON CONFLICT (user_id) DO UPDATE SET
    learner_name = EXCLUDED.learner_name,
    lpt_level = EXCLUDED.lpt_level,
    major = EXCLUDED.major,
    daily_question_goal = EXCLUDED.daily_question_goal,
    survey_completed = EXCLUDED.survey_completed,
    updated_at = now();
END;
$$;

REVOKE ALL ON FUNCTION public.admin_update_learner(uuid, text, text, text, integer, boolean) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.admin_update_learner(uuid, text, text, text, integer, boolean) TO authenticated;

-- 3. Grant or revoke admin access (with self-lockout protection)
CREATE OR REPLACE FUNCTION public.admin_set_role(
  target_email text,
  make_admin boolean
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  caller_email text := lower(COALESCE(auth.jwt() ->> 'email', ''));
  clean_target text := lower(trim(COALESCE(target_email, '')));
BEGIN
  IF NOT public.is_bloom_admin() THEN
    RAISE EXCEPTION 'Forbidden: admin access required';
  END IF;

  IF clean_target = '' THEN
    RAISE EXCEPTION 'Target email is required';
  END IF;

  IF NOT make_admin AND clean_target = caller_email THEN
    RAISE EXCEPTION 'You cannot revoke your own admin access.';
  END IF;

  IF make_admin THEN
    INSERT INTO public.admin_users (email, role)
    VALUES (clean_target, 'admin')
    ON CONFLICT (email) DO UPDATE SET role = 'admin';
  ELSE
    DELETE FROM public.admin_users WHERE lower(email) = clean_target;
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.admin_set_role(text, boolean) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.admin_set_role(text, boolean) TO authenticated;

-- 4. Temporarily suspend or permanently ban a user (sets native auth.users.banned_until
--    so Supabase Auth immediately blocks logins & token refreshes, AND revokes sessions).
CREATE OR REPLACE FUNCTION public.admin_suspend_user(
  target_user_id uuid,
  suspend_until timestamptz,
  reason text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
BEGIN
  IF NOT public.is_bloom_admin() THEN
    RAISE EXCEPTION 'Forbidden: admin access required';
  END IF;

  IF target_user_id = auth.uid() THEN
    RAISE EXCEPTION 'You cannot ban or suspend your own admin account.';
  END IF;

  UPDATE auth.users
     SET banned_until = suspend_until,
         updated_at = now()
   WHERE id = target_user_id;

  -- Revoke active refresh tokens / sessions immediately
  DELETE FROM auth.sessions WHERE user_id = target_user_id;
  DELETE FROM auth.refresh_tokens WHERE user_id = target_user_id::text;

  -- Record optional moderation reason on profile
  INSERT INTO public.user_profiles (user_id, ban_reason, updated_at)
  VALUES (target_user_id, NULLIF(trim(COALESCE(reason, '')), ''), now())
  ON CONFLICT (user_id) DO UPDATE SET
    ban_reason = NULLIF(trim(COALESCE(reason, '')), ''),
    updated_at = now();
END;
$$;

REVOKE ALL ON FUNCTION public.admin_suspend_user(uuid, timestamptz, text) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.admin_suspend_user(uuid, timestamptz, text) TO authenticated;

-- 5. Lift a ban or temporary suspension
CREATE OR REPLACE FUNCTION public.admin_unban_user(
  target_user_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
BEGIN
  IF NOT public.is_bloom_admin() THEN
    RAISE EXCEPTION 'Forbidden: admin access required';
  END IF;

  UPDATE auth.users
     SET banned_until = NULL,
         updated_at = now()
   WHERE id = target_user_id;

  UPDATE public.user_profiles
     SET ban_reason = NULL,
         updated_at = now()
   WHERE user_id = target_user_id;
END;
$$;

REVOKE ALL ON FUNCTION public.admin_unban_user(uuid) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.admin_unban_user(uuid) TO authenticated;

-- 6. Permanently delete a user account from auth.users (cascades all user data)
CREATE OR REPLACE FUNCTION public.admin_delete_user(
  target_user_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  target_email text;
BEGIN
  IF NOT public.is_bloom_admin() THEN
    RAISE EXCEPTION 'Forbidden: admin access required';
  END IF;

  IF target_user_id = auth.uid() THEN
    RAISE EXCEPTION 'You cannot delete your own admin account.';
  END IF;

  SELECT email INTO target_email FROM auth.users WHERE id = target_user_id;

  IF target_email IS NOT NULL THEN
    DELETE FROM public.admin_users WHERE lower(email) = lower(target_email);
  END IF;

  DELETE FROM auth.sessions WHERE user_id = target_user_id;
  DELETE FROM auth.refresh_tokens WHERE user_id = target_user_id::text;
  DELETE FROM auth.users WHERE id = target_user_id;
END;
$$;

REVOKE ALL ON FUNCTION public.admin_delete_user(uuid) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.admin_delete_user(uuid) TO authenticated;
