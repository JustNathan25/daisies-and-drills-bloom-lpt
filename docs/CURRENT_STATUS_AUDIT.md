# Daisies&Drills: Bloom LPT — Current Status & UI Functionality Audit

> **Snapshot:** Commit `7dfd98e` (`main`) • **Generated:** December 3, 2026  
> **Stack:** Flutter 3.50.1 / Dart 3.14.0 • Supabase (`Bloom-LPT`, `ap-southeast-1`) • Native Android Kotlin (AppWidget + AlarmManager Notifications)  
> **Automated Verification:** `flutter analyze` (**0 issues**) • `flutter test` (**10/10 tests passing**) • `flutter build apk --debug` (**passing**)

---

## 1. Executive Summary

**Daisies&Drills: Bloom LPT** is in a strong, functional pre-release state. All core study loops — account auth, one-time new-account survey, PRC-aligned reviewers, Practice/Timed/Mock quizzes, Smart LPT Adaptive Algorithm (SM-2 + PRC Priority + 40/40/20 Mixer), daily streaks, offline-first Supabase sync, heads-up Android notifications, and the native Android **Today's Mini Drill** Home Screen Widget — are implemented and verified.

However, **6 specific UI/integration items remain partially functional, static, or in need of polish** before a public Play Store / production launch. They are clearly documented in **Section 3** and **Section 4** below.

---

## 2. Working Features (Verified Functional End-to-End)

### Authentication, Onboarding & Account Management
- **Intro Splash Screen (`lib/screens/splash_screen.dart`):** Official `Daisies&Drills` logo, animated progress bar, auto-advance, and `Enter Study Hub` CTA.
- **Email/Password Sign In & Sign Up (`lib/screens/auth_screen.dart`):** Matches Google Stitch *Sign In & Sign Up* design; Sample Preview and redundant LPT Specialization removed; password visibility toggles; validation; saves Full Name to profile.
- **Email Verification (`lib/screens/auth_screen.dart`):** Matches Stitch *Confirm Verification Code* screen with 6 individual auto-advancing OTP boxes (with paste support), `Verify & Continue`, `Resend code`, `Use a different email address`, and `Confirmed via email link? Continue` fallback for Supabase Free Tier.
- **New Account Survey (`lib/screens/onboarding_screen.dart`):** Matches Stitch 5-step survey + **Study Plan Ready** summary card. Enforced via Supabase `user_profiles.survey_completed` + local `accountUserId` isolation so it **triggers ONLY for newly created accounts and runs strictly once per account**.

### Study Engine & Adaptive Algorithm
- **Smart LPT Adaptive Study Algorithm (`lib/services/lpt_study_algorithm.dart`):**
  - **SM-2 Spaced Repetition (`QuestionMemoryState`):** Per-question `repetitions`, `intervalDays`, `easeFactor`, and `lapses` (`1d → 2d/4d → 7d → 14d → 30d`, resetting to `1d` on missed items).
  - **PRC Exam-Impact Priority Scoring:** Ranks subjects by `PRC Weight × Accuracy Gap × 50% Floor-Rule Boost × Recency Decay × Survey Focus`.
  - **40 / 40 / 20 Adaptive Drill Mixer + Bloom's Taxonomy Ramp:** Mixes overdue/missed items, unseen high-yield items (ramping to HOTS situational items at `≥ 75%` mastery), and mastered reinforcement items.
  - **Exam-Countdown Phase Shifting:** Adapts study recommendations across `Foundation Phase` (`> 45d`), `Reinforcement Phase` (`15–45d`), and `Final Crunch` (`< 15d`).
- **PRC LET Content Bank (`lib/data/lpt_content_bank.dart`, `profed_gened_questions.dart`, `major_questions.dart`):** 67 board-style questions + 19 structured reviewers covering 5 ProfEd TOS clusters, 5 GenEd subjects, and all 9 Secondary BSEd majors (plus remote CMS merge from `public.lpt_questions`).

### Core App Screens
- **Home Dashboard (`lib/screens/home_screen.dart`):** Personalized greeting, exam countdown, `"What should I study today?"` recommendation card, resumable unfinished quiz draft card, compact Practice Summary, Quick Access (`Missed Items`, `Saved Questions`), and Detailed Progress link.
- **Learn / Study Materials (`lib/screens/materials_screen.dart`):** Real-time keyword search, `All` / `Saved (N)` / subject filter chips, Continue Reviewing card, full module reader with key points & board example, direct topic quiz launcher, bookmark toggle, and `Mark Lesson Completed`.
- **Practice Hub (`lib/screens/quiz_hub_screen.dart`):** Mode switcher (**Practice Mode**, **Timed Drill**, **Mock Examination**), configurable item count (`5`/`10`/`15`/`All`) & timer, true **PRC-weighted Mock Exam** sampling (40/60 BEEd & 20/40/40 BSEd), subject quizzes with First/Best/Attempts stats, and PRC TOS sub-category chips.
- **Quiz Engine & Results (`lib/screens/quiz_screen.dart`, `lib/screens/quiz_result_screen.dart`):** Live countdown timer with auto-submit, Practice Mode instant feedback & rationale toggle, Question Navigator grid, Bookmark toggle, Pause/Save offline draft, Previous/Next/Submit confirmation, unlimited retakes, First/Latest/Best score tracking, and full answer explanations.
- **Progress Analytics (`lib/screens/progress_screen.dart`):** PRC-weighted Practice Accuracy, 50% Floor-Rule warning banner, Questions Answered / Review Coverage / Mock Exam Performance tiles, weakest-subject adaptive drill button, per-subject mastery bars with `< 5 items` small-sample flag, and Recent Sessions history.
- **Daily Study Streak Engine (`lib/state/bloom_app_state.dart`, `lib/widgets/bloom_components.dart`):** Starts at `0` for every new account, increments once per calendar day on real study activity, tracks `bestStreakDays`, auto-resets on missed calendar days, syncs to Supabase, and opens an interactive 7-day Streak Sheet from any screen.

### Profile, Notifications, Home Widget & Performance
- **Profile Dashboard (`lib/screens/profile_screen.dart`):** Matches Stitch *Profile Dashboard* design; interactive AppBar streak pill; editable display name; interactive Target Exam pill & 3 stat tiles (`Days left`, `Drills`, `Saved`); Daily Study Reminder toggle + custom time picker + **Send Test Pop-up**; Dark Mode; Display & Accessibility sheet (Text Size `S/M/L`, Language, Reduced Motion); Specialization & Exam Date editor; Saved Questions launcher; awaited Cloud Sync with spinner & status feedback; Replay Intro Splash; Reset All Progress; Log Out confirmation dialog.
- **Android Heads-Up Pop-Up Notifications & Post-Install Permission (`BloomReminderReceiver.kt`, `MainActivity.kt`, `main.dart`):** `IMPORTANCE_HIGH` pop-up banners outside the app, `AlarmManager` daily scheduling, and one-time post-install **Allow Study Reminders?** approval dialog triggering Android 13+ `POST_NOTIFICATIONS`.
- **Native Android Home Screen Widget (`BloomDailyQuizWidgetProvider.kt`, `widget_settings_screen.dart`):** Exact Stitch *Today's Mini Drill* 2×2 interactive widget on the phone home screen, instant Leaf Green / Crimson grading without opening the app, two-way sync back to `BloomAppState` on resume, one-tap **Add Widget to Home Screen**, Light/Dark widget theme, Show Daily Streak toggle, Question Source selector, and 12-question adaptive auto-rotation pool (`6h` / `12h` / `Daily`).
- **Low-End Device Performance Optimizations:** Cached `BloomTypography` styles & singleton `ThemeData`, memoized `modules`/`allQuestions`, lazy tab loading with `RepaintBoundary`, bounded logo decoding (`cacheWidth`/`cacheHeight`), and Android R8 `isMinifyEnabled` + `isShrinkResources` for release builds.

---

## 3. Not Working / Partially Functional / Still Static (UI & Integration Audit)

| # | Screen / Component | File | Current Status | What Needs Fixing |
|---|---|---|---|---|
| **1** | **Continue with Google** button | `lib/screens/auth_screen.dart`<br>`android/app/src/main/AndroidManifest.xml`<br>`lib/services/supabase_sync_service.dart` | **Partially Wired (Fails OAuth round-trip)** | Calls `signInWithOAuth(OAuthProvider.google)` without a `redirectTo` deep link, `AndroidManifest.xml` has no custom URL scheme `<intent-filter>` to return from the browser, `authStateChanges` is not subscribed in `BloomAppState`, and Google OAuth must be enabled in the Supabase Dashboard. |
| **2** | **Forgot password?** link | `lib/screens/auth_screen.dart`<br>`lib/services/supabase_sync_service.dart`<br>`android/app/src/main/AndroidManifest.xml` | **Partially Wired (Email sends, cannot finish in-app)** | `resetPasswordForEmail()` sends the email, but there is no deep-link `redirectTo`, no `AuthChangeEvent.passwordRecovery` listener, and no in-app **"Set New Password"** dialog (`updateUser(UserAttributes(password: ...))`). |
| **3** | **Filipino (`fil`) Language Toggle** | `lib/screens/profile_screen.dart` (works)<br>`lib/screens/home_screen.dart`, `materials_screen.dart`, `quiz_hub_screen.dart`, `quiz_screen.dart`, `quiz_result_screen.dart`, `progress_screen.dart`, `widget_settings_screen.dart`, `auth_screen.dart`, `onboarding_screen.dart` | **Partially Localized (Mostly Static English)** | Switching to Filipino updates the bottom nav bar, Profile screen, and a few top-level titles, while most body copy, buttons, cards, dialogs, and empty states across the rest of the app remain hardcoded in English. |
| **4** | **Home "Continue Reviewing" & Unfinished Module Card** | `lib/screens/home_screen.dart` (L57–58, L287–288) | **Partially Functional (Indirect Navigation)** | Tapping *"Continue Reviewing"* or an unfinished-module recommendation switches to the **Learn** tab (`onNavigateTab(1)`) instead of opening that specific reviewer module reader directly. |
| **5** | **Widget Settings Live Preview `"Open App"` Link** | `lib/screens/widget_settings_screen.dart` (L509–512) | **Static Text in Preview** | `"Open App"` works on the real Android Home Screen Widget (`PendingIntent`), but inside the in-app Live Preview card it is plain static `Text` (not clickable). |
| **6** | **Release Signing Key (`build.gradle.kts`)** | `android/app/build.gradle.kts` (L35–36) | **Debug Key Used for Release** | `buildTypes.release` currently uses `signingConfigs.getByName("debug")`. Must be replaced with a real release keystore before Play Store distribution. |

---

## 4. Areas Needing Improvement / Cleanup (Non-Blocking)

1. **Question Bank Size for Full Mock Exams:**
   - Currently **67 questions** across all subjects & 9 majors (a real PRC LET mock exam is 150 items per component). Expanding the bank (or adding an in-app **Admin CMS** screen backed by the existing `public.lpt_questions` table) will make full-length mock exams much richer.
2. **Dead Preview-Mode Plumbing:**
   - `isPreviewMode`, `enterPreviewMode()`, `exitPreviewMode()`, and preview banners in `lib/main.dart`, `lib/screens/home_screen.dart`, and `lib/screens/profile_screen.dart` are now unreachable since `Explore Sample Preview` was removed from `AuthScreen`. Safe to keep or clean up.
3. **Android Device Reboot Rescheduling for Notifications:**
   - `AlarmManager` schedules are cleared by Android when a phone reboots. Adding a `RECEIVE_BOOT_COMPLETED` permission + boot receiver would automatically re-register the user's daily study reminder after a device restart.
4. **iOS Home Screen Widget & Local Notifications:**
   - Native Home Screen Widget (`AppWidgetProvider`) and `AlarmManager` notifications are currently implemented for **Android**. iOS (`WidgetKit` + `UNUserNotificationCenter`) has not been implemented yet.
5. **Cloud Sync for SM-2 Details (`ease_factor`, `repetitions`, `lapses`):**
   - `next_review_at` syncs to `public.user_question_states` in Supabase, while granular SM-2 fields (`ease_factor`, `repetitions`, `lapses`) are currently stored locally in `SharedPreferences` and approximated on fresh-device re-login.

---

## 5. Recommended Priority Fix Order

1. **High Priority (User-Facing Auth Polish):** Wire Android deep link + `authStateChanges` + **"Set New Password"** dialog so **Forgot password?** and **Continue with Google** work end-to-end (or temporarily hide **Continue with Google** until Google OAuth credentials are added in Supabase).
2. **Medium Priority (UX Polish):** Make Home's **Continue Reviewing** open the exact module reader directly, and add `RECEIVE_BOOT_COMPLETED` so daily notifications survive phone restarts.
3. **Medium Priority (Localization):** Complete `appState.tr(...)` coverage across Home, Learn, Practice, Quiz, Progress, and Widget Settings for full English/Filipino parity.
4. **Growth Priority (Content Scale):** Build the **Admin CMS** screen for `public.lpt_questions` to grow the bank from 67 → 500+ PRC LET items without rebuilding the app.
