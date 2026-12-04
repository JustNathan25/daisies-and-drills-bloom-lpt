# Security Audit & Production Hardening Guide

**App:** Daisies & Drills: Bloom LPT  
**Scope:** Flutter/Dart codebase, Android & iOS native configurations, Supabase SQL migrations / RLS policies, Storage policies, and Supabase Edge Functions.

---

## Objective

Act as a mobile and Supabase application security engineer. Audit this Dart/Flutter codebase (Android, iOS, SQL migrations, and Supabase Edge Functions) and apply security hardening fixes for a production release **without altering the UI**.

---

## Strict UI Preservation Rules (Do Not Violate)

- **Do NOT** modify any Flutter widget trees, layouts, `Theme`s, `TextStyle`s, colors, padding, animations, icons, assets, or screen navigation flows.
- **Do NOT** change user-facing copy, dialog designs, or visual error/loading states.
- **Only** touch Dart screen/controller/service files if strictly required to remove exposed secrets, configure secure session storage, or route sensitive calls through a Supabase Edge Function—and keep all existing UI states and visual behavior identical.

---

## Security Audit & Hardening Checklist

### 1. Supabase Row-Level Security (RLS) & Database Policies
- Audit all SQL schema/migration files to verify `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;` is enabled on **every** table in the `public` schema.
- Verify every table has explicit, least-privilege policies for `SELECT`, `INSERT`, `UPDATE`, and `DELETE` using `(select auth.uid()) = user_id` (or appropriate ownership/role checks)—ensure no tables have permissive `USING (true)` policies for `anon` or `authenticated` roles unless strictly meant for public read-only reference data.
- Prevent privilege escalation: ensure users cannot update protected columns on their own profile/user rows (such as `role`, `is_admin`, or `credits`) directly from the Flutter client.
- Check PostgreSQL views and functions (`SECURITY DEFINER`) to ensure they set `search_path = ''` and do not bypass RLS unintentionally.

### 2. Supabase Keys & Secrets Exposure
- Scan all Dart files, `.env` files, `pubspec.yaml` assets, and native Android/iOS files for the Supabase `service_role` key or database connection strings—if found anywhere in the Flutter app, remove them immediately (only the Supabase URL and `anon` / publishable key belong in the mobile client).
- Move any third-party secret keys (external APIs, AI keys, email/SMS keys) out of the Flutter app and into Supabase Edge Functions using `Deno.env.get(...)`.
- Ensure `.env` files and Android signing keystores are listed in `.gitignore`.

### 3. Supabase Storage Bucket Security
- Audit storage bucket policies in `storage.objects`: ensure private user files (avatars, documents, uploads) use private buckets with folder-level RLS (`(storage.foldername(name))[1] = (select auth.uid())::text`) and signed URLs rather than public buckets.
- Restrict allowed MIME types and file sizes on uploads.

### 4. Secure Session Storage & Auth Deep Links (Android & iOS)
- Ensure `Supabase.initialize` uses secure encrypted storage (`flutter_secure_storage` via a custom `LocalStorage` implementation) instead of unencrypted `SharedPreferences` so auth/refresh tokens stay in iOS Keychain and Android Keystore.
- Verify OAuth / magic-link deep link redirect URLs in `AndroidManifest.xml` (App Links) and `Info.plist` (Associated Domains / custom schemes) are locked to the app's exact scheme/domain and do not allow open redirects.
- Ensure `Supabase.instance.client.auth.signOut()` clears all local cached user data.

### 5. Supabase Edge Functions & Server-Side Logic
- Verify every Edge Function validates the incoming `Authorization` JWT header (`supabase.auth.getUser()`) before executing actions—never trust a `user_id` or `role` passed in the request body.
- Add strict input validation and rate limiting on all Edge Function payloads, and restrict CORS headers where applicable.

### 6. Network & Native Mobile Hardening
- Enforce HTTPS for all network calls and remove any debug SSL overrides (`badCertificateCallback` returning `true`).
- In `AndroidManifest.xml` and `Info.plist`, ensure cleartext HTTP traffic and `NSAllowsArbitraryLoads` are disabled for production builds, and set `android:exported="false"` on internal components.
- Strip or guard `print()` / `debugPrint()` statements with `kReleaseMode` so auth tokens, JWTs, or user PII are never logged in release builds.

---

## Execution Steps

1. **Audit & Vulnerability Report:** List all security vulnerabilities found (ranked **Critical**, **High**, **Medium**) with exact file paths and line numbers, and note any file where a minimal non-visual Dart service/auth storage update is needed.
2. **Apply Hardening Fixes:** Apply the security fixes across SQL/RLS migrations, Supabase Edge Functions, Dart services, and native configs without modifying any UI/widget layout code.
3. **Manual Verification Checklist:** Provide a short checklist of manual steps to verify in the Supabase Dashboard (such as confirming RLS is toggled ON for every table in Table Editor, verifying Redirect URLs in **Authentication → URL Configuration**, setting Edge Function secrets, and building the release binary with `--obfuscate --split-debug-info`).
