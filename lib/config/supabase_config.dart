/// Supabase project configuration for Daisies & Drills: Bloom LPT.
/// Uses the public publishable key (safe for mobile/web clients; all data
/// access is enforced by Postgres Row-Level Security).
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://zeropjxksxjpdgfddxiq.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_2zCHVXmljxklGmTFagtsGw_Svui2Q2T',
  );

  /// Feature flag for email OTP confirmation on new account sign-ups.
  /// Kept `false` during testing (pair with Supabase Dashboard -> Authentication
  /// -> Providers -> Email -> "Confirm email" OFF). Flip to `true` when ready
  /// to enforce email verification via Custom SMTP (e.g. Brevo).
  static const bool requireEmailConfirmation = false;
}
