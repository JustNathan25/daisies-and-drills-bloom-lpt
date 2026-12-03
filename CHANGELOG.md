# Changelog

All notable changes to **Daisies & Drills: Bloom LPT** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

### Added
- Initial project structure and planning documentation (`README.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/DESIGN_SYSTEM.md`, `docs/ROADMAP.md`).
- Environment template (`.env.example`), base `.gitignore`, and structured commit template (`.gitmessage`).
- Scaffolded Flutter 3.50.1 / Dart 3.14.0 project (`bloom_lpt`, org `com.daisiesanddrills`) with Android, iOS, and Web targets.
- Implemented the full Google Stitch–aligned **Daisies & Drills: Bloom LPT** Flutter MVP:
  - Stitch design tokens theme (`lib/theme/bloom_theme.dart`) with Sunflower Yellow (`#FFC815`), Logo Espresso (`#3A1D0C`), Warm Paper-White (`#FEFCF7`), Leaf Green (`#2B5000`), Crimson (`#BA1A1A`), and Google Fonts (`Instrument Sans`, `Alata`, `Source Code Pro`).
  - LPT data models, sample ProfEd/GenEd/Specialization question bank & study modules, and reactive app state (`lib/models/bloom_models.dart`, `lib/data/sample_lpt_data.dart`, `lib/state/bloom_app_state.dart`).
  - Shared UI primitives and 5-tab mobile bottom navigation (`lib/widgets/bloom_components.dart`).
  - All 6 Stitch screens plus Quiz Hub and Profile (`IntroSplashScreen`, `HomeDashboardScreen`, `StudyMaterialsScreen`, `PracticeQuizScreen`, `QuizResultScreen` with 75% benchmark and 2-retake / review-lock rule, `MyProgressScreen`, `QuizHubScreen`, and `ProfileScreen`).
  - Widget test suite (`test/widget_test.dart`).

### Updated
- Synced `docs/DESIGN_SYSTEM.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, and `docs/ROADMAP.md` with the official Google Stitch design (**Bloom LPT Review App**), including exact color/typography/spacing tokens, 5-tab navigation, 6 designed screens, 75% LPT passing benchmark, and the 2-retake / review-lock quiz rule.
- Locked in **Flutter** as the frontend framework in `docs/ARCHITECTURE.md` and added Flutter/Dart ignore rules to `.gitignore`.
- Expanded `test/widget_test.dart` to 6 end-to-end widget tests covering Intro Splash, all 5 tabs, Study Materials filters/reader, Practice Quiz -> Result (75% benchmark, 2-retake decrement, review-locks-retakes), bookmarking, and Progress weak-topic drills.
- Polished retake badge singular/plural grammar (`1 retake left` vs `2 retakes left`) in `lib/screens/quiz_result_screen.dart`.
- Added the official **Daisies & Drills: Bloom LPT** logo (`assets/images/app_logo.jpg`), generated Android (adaptive & legacy), iOS, and Web launcher icons via `flutter_launcher_icons`, updated the in-app Splash & Top Header to display the real emblem, and set the app display name to `Daisies&Drills` across Android, iOS, and Web.
- Converted the app into a **consumer-ready zero-pre-data PRC LET/LPT review app**:
  - Added first-run **Onboarding Screen** (`lib/screens/onboarding_screen.dart`) to capture learner name, PRC LET level (**Elementary BEEd 40/60** or **Secondary BSEd 20/40/40**), Area of Specialization (Major), and target exam date.
  - Added local persistence via `shared_preferences` (`lib/state/bloom_app_state.dart`) starting from `0` streak, `0` drills, `0%` readiness, and `0` sessions, plus a **Reset All Progress** action in Profile.
  - Replaced mock sample data with **30 authentic PRC Enhanced TOS–aligned LPT questions** (with Revised Bloom's Taxonomy tags) and **10 structured PRC reviewers** (`lib/data/lpt_content_bank.dart`).
  - Implemented official **PRC Weighted Rating** and the **50% Floor Rule** check across Quiz Result and My Progress.
- Connected **Supabase** (`Bloom-LPT`, region `ap-southeast-1`, project `zeropjxksxjpdgfddxiq`) with Email/Password Auth + Offline-First Guest Mode:
  - Applied Postgres schema migration `bloom_lpt_initial_schema` (`user_profiles`, `user_quiz_sessions`, `user_question_states`, `user_module_progress`) with strict Row-Level Security (zero Security Advisor issues).
  - Added `supabase_flutter`, `lib/config/supabase_config.dart`, `lib/services/supabase_sync_service.dart`, and required `lib/screens/auth_screen.dart` with **Email OTP confirmation code** (`verifyOTP` + `resend`) — Guest Mode removed so every LPT taker signs up and verifies their email before entering the app.
- Upgraded **Practice Quiz & Timed Mock Exam** (`lib/screens/quiz_screen.dart`, `lib/screens/quiz_hub_screen.dart`) with Instant Feedback & Rationale toggle, Previous/Next controls, interactive Question Navigator grid, real countdown timer with auto-submit, exit/unanswered confirmation dialogs, and configurable drill length (`5`, `10`, `15`, or `All`).
- Implemented real calendar-based **Daily Study Streak** engine (`lib/state/bloom_app_state.dart`, `lib/widgets/bloom_components.dart`, Supabase migration `bloom_lpt_streak_tracking`): automatic midnight/missed-day reconciliation on app load & resume, `bestStreakDays` personal record, 7-day activity history synced to Supabase, and an interactive **Daily Study Streak** bottom sheet when tapping the streak pill.
- Expanded PRC LET/LPT content to **67 authentic board-style questions** and **19 structured reviewers** organized by official PRC Enhanced TOS clusters:
  - **ProfEd (5 PRC TOS Clusters):** *The Teaching Profession (15%)*, *Curriculum, Methods & EdTech (30%)*, *Child & Adolescent Learners (20%)*, *Assessment of Learning (15%)*, and *Field Study & Teaching Internship (20%)*.
  - **GenEd (5 Subject Areas):** *English*, *Filipino*, *Mathematics*, *Science*, and *Social Sciences & Ethics*.
  - **Secondary Area of Specialization (All 9 Majors):** Dedicated reviewers and board quizzes for *English*, *Filipino*, *Mathematics*, *Biological Science*, *Physical Science*, *Social Studies*, *Values Education*, *MAPEH*, and *TLE / TVTEd* — automatically filtered to the user's chosen major.
  - Added **Drill by PRC Subject Area (TOS)** chips in `QuizHubScreen` and **Drill This Subject Area** button inside every reviewer reader in `StudyMaterialsScreen`.
- Added comprehensive app summary documentation (`docs/APP_SUMMARY.md`) linked from `README.md`.
- Completed **UX Optimization & Learning System Upgrade** (Phases 1–13):
  - Simplified navigation to 4 focused bottom tabs (`Home`, `Learn`, `Practice`, `Progress`) with Profile & Settings in the top-right header menu.
  - Redesigned Home Dashboard around a personalized **"What should I study today?"** recommendation engine, progressive **Continue Reviewing** card (resumable quiz drafts & unfinished modules), compact Practice Summary, Quick Access, and Detailed Progress link.
  - Reduced onboarding friction (optional skippable exam date) and added **Explore Sample Preview** on AuthScreen while keeping verified Supabase accounts & RLS intact.
  - Upgraded Quiz & Exam system into 3 distinct modes (**Practice Mode**, **Timed Drill**, **Mock Examination**), removed arbitrary retake lockouts, kept explanations always accessible, and added **First / Latest / Best** attempt tracking (`user_quiz_attempt_stats`).
  - Added honest Progress labels (*Practice Accuracy*, *Subject Performance*, *Questions Answered*, *Review Coverage*, *Mock Exam Performance*) with small-sample (`< 5 items`) indicators.
  - Added Supabase CMS table (`public.lpt_questions`) with admin-only write RLS via `app_metadata.role = 'admin'`, spaced-repetition scheduling (`next_review_at`), deduplicated offline-first sync, and offline/sync status indicator.
  - Added **Dark Mode** (warm espresso theme), **Text Size** (`S`/`M`/`L`), **Reduced Motion**, **English / Filipino** language toggle, and optional study reminders in Profile & Settings.
- Redesigned **Profile Dashboard** (`lib/screens/profile_screen.dart`, `lib/main.dart`) to match the updated Google Stitch *Bloom LPT Review App* Profile Dashboard screen:
  - Student Identity Card with Sunflower Yellow initials avatar, editable name, LPT track summary, target exam pill, and 3-column stat row (`Days left`, `Drills`, `Saved`).
  - Clean divided **Study Preferences** card (`Daily Study Reminder`, `Dark Mode`, and `Display & Accessibility` bottom sheet for Text Size, Language, and Reduced Motion).
  - Clean divided **Account** card (`Specialization & Exam Date`, `Saved Questions` direct practice launcher, `Cloud Sync`, `Replay Intro Splash`, and `Reset All Progress`) plus a destructive outlined **Log Out** button.
- Enhanced **Profile Dashboard** interactivity (`lib/screens/profile_screen.dart`, `lib/state/bloom_app_state.dart`, `lib/main.dart`):
  - Made the AppBar Streak Pill open the 7-day **Daily Study Streak** sheet, and made the Target Exam Pill and all 3 identity stat tiles (**Days left**, **Drills**, **Saved**) directly interactive.
  - Added persisted custom **Daily Study Reminder** time picker (`showTimePicker`), real awaited **Cloud Sync** success/error feedback with loading indicator, **Log Out** confirmation dialog, and live English/Filipino localization on Profile.
- Redesigned **Sign In, Sign Up & Confirm Verification Code** (`lib/screens/auth_screen.dart`, `lib/main.dart`, `lib/services/supabase_sync_service.dart`, `lib/state/bloom_app_state.dart`) to match the exact Google Stitch *Bloom LPT Review App* screens and removed **Explore Sample Preview**:
  - Centered `96×96` official logo emblem, `Bloom LPT` heading, clean `Sign In` / `Sign Up` segmented tabs inside an elevated card, password visibility toggles, **Forgot password?** (wired to Supabase `resetPasswordForEmail`), **LPT Specialization** selector on Sign Up, and **Continue with Google** button.
  - Updated **Confirm your email** verification step with contextual back/logo header, `64×64` mail badge, 6 individual auto-advancing OTP digit boxes, `Verify & Continue`, `Resend code`, and Free-tier email confirmation link fallback.
- Replaced new-account onboarding with the Google Stitch **New Account Survey** (`lib/screens/onboarding_screen.dart`, `lib/state/bloom_app_state.dart`, `lib/screens/home_screen.dart`):
  - Exact Stitch 5-step survey UI with thin progress bar, Skip/Back navigation, selectable cards, and **Study Plan Ready** summary card before entering Home Dashboard.
  - Combines the 3 core Stitch questions (**Course**, **Priority LPT Exam Area**, **Daily Pace**) with 2 algorithm-driving questions (**Preferred Study Style** and **Current LET Confidence**).
  - Survey answers actively drive the user's PRC track, weekly drill goal, recommended session length & mode, `What should I study today?` recommendations, adaptive question difficulty ordering, and spaced-repetition intervals.
  - Applied Supabase migration `bloom_lpt_account_survey` (`survey_completed` + 5 survey columns on `public.user_profiles`, backfilled `true` for all existing accounts) and per-account `accountUserId` state isolation so the survey **only triggers for newly created accounts and runs strictly once per account**.
- Built the **Smart LPT Adaptive Study Algorithm** (`lib/services/lpt_study_algorithm.dart`, wired into `BloomAppState`, `HomeDashboardScreen`, and `QuizHubScreen`):
  - **SM-2 Spaced Repetition (`QuestionMemoryState`)**: Per-question `repetitions`, `intervalDays`, `easeFactor`, and `lapses` (`1d → 2d/4d → 7d → 14d → 30d`, resetting to `1d` on missed items).
  - **PRC Exam-Impact Priority Scoring**: Ranks subjects by `PRC Weight × Accuracy Gap × 50% Floor-Rule Boost × Recency Decay × Survey Focus`.
  - **40 / 40 / 20 Adaptive Drill Mixer + Bloom's Taxonomy Ramp**: Dynamically builds drills from overdue/missed items, unseen high-yield items (auto-ramping to HOTS board items once mastery ≥ 75%), and mastered reinforcement items.
  - **Exam-Countdown Phase Shifting**: Automatically shifts between `Foundation Phase` (> 45d), `Reinforcement Phase` (15–45d), and `Final Crunch` (< 15d).
- Added native Android **Daily Quiz Home Screen Widget** (`Today's Mini Drill`) matching the Google Stitch design + in-app **Home Screen Widget Settings** (`lib/screens/widget_settings_screen.dart`, `lib/services/home_widget_bridge.dart`, `BloomDailyQuizWidgetProvider.kt`, `MainActivity.kt`):
  - Interactive 2×2 answer grid right on the phone's home screen with immediate Leaf Green / Crimson feedback, streak footer, `Open App` shortcut, and two-way sync back to `BloomAppState` on app resume.
  - One-tap **Add Widget to Home Screen** (`requestPinAppWidget`) plus live-updating settings for Question Source (`Smart Adaptive`, `GenEd`, `ProfEd`, `Specialization`), Show Daily Streak, Light/Dark Widget Theme, Auto-Refresh Schedule, and **Load Next Question Now**.
- **Low-End Device Performance Optimizations** (`lib/theme/bloom_theme.dart`, `lib/state/bloom_app_state.dart`, `lib/main.dart`, `android/app/build.gradle.kts`):
  - Cached all 13 `BloomTypography` base `GoogleFonts` styles and singleton `ThemeData` instances to eliminate per-frame font-map allocations and full-tree theme cascades.
  - Memoized `BloomAppState.modules` and `BloomAppState.allQuestions` (auto-invalidated on state changes) to cut redundant list/map allocations per frame.
  - Added lazy tab instantiation (`_visitedTabs`) + `RepaintBoundary` isolation in `BloomMainShell`, bounded `cacheWidth`/`cacheHeight` image decoding for the brand logo (~90% lower image RAM), and enabled R8 `isMinifyEnabled` + `isShrinkResources` for lean Android release APKs.
- **Completed Remaining Partially-Wired Features** (`BloomReminderReceiver.kt`, `BloomDailyQuizWidgetProvider.kt`, `MainActivity.kt`, `home_widget_bridge.dart`, `bloom_app_state.dart`, `quiz_hub_screen.dart`, `materials_screen.dart`):
  - **Real Android Daily Study Notifications**: Added `POST_NOTIFICATIONS` permission, `BloomReminderReceiver.kt`, and `AlarmManager` scheduling wired to Profile's Daily Study Reminder toggle & time picker.
  - **Real Home Screen Widget Auto-Rotation (`6h` / `12h` / `Daily`)**: Pushes a 12-question adaptive rotation pool + refresh cadence to `BloomDailyQuizWidgetProvider` so the widget automatically rotates to fresh questions on schedule outside the app.
  - **Complete Multi-Device Cloud Sync**: Reconstructs per-subject accuracy counters & SM-2 memory states on fresh device re-login, pushes `user_question_states` & saved modules during full sync, and syncs widget answers & remote CMS bookmarks to Supabase.
  - **True PRC-Weighted Mock Exams & Saved Reviewers Filter**: `_buildMockExamPool()` now enforces exact 40/60 (BEEd) or 20/40/40 (BSEd) subject ratios, and Study Materials now includes a **Saved (N)** filter chip.
- **Heads-Up Pop-Up Notifications & Post-Install Permission Approval** (`BloomReminderReceiver.kt`, `MainActivity.kt`, `home_widget_bridge.dart`, `main.dart`, `profile_screen.dart`):
  - Upgraded study reminder notifications to `IMPORTANCE_HIGH` with vibration & public lock-screen visibility so alerts appear as heads-up pop-up banners outside the app.
  - Added a one-time post-install **Allow Study Reminders?** approval dialog on first dashboard entry that triggers Android's system `POST_NOTIFICATIONS` prompt and auto-enables daily reminders if approved.
  - Added a **Send Test Pop-up** pill under Daily Study Reminder in Profile to test live heads-up pop-up banners anytime.
- Removed the redundant **LPT Specialization** dropdown from the **Sign Up** form (`lib/screens/auth_screen.dart`) since new accounts select their Education course in the post-signup **New Account Survey**.
- Added comprehensive current status & UI functionality audit report (`docs/CURRENT_STATUS_AUDIT.md`).
- Configured production Android release signing (`android/app/build.gradle.kts`, `.gitignore`) loading upload keystore credentials from gitignored `android/key.properties` (`alias: bloom_lpt`, RSA 2048-bit) and verified both `app-release.apk` and `app-release.aab` signatures with `apksigner` and `jarsigner`.
- Fixed incomplete navigation and UI interactions (`lib/screens/home_screen.dart`, `lib/screens/materials_screen.dart`, `lib/screens/widget_settings_screen.dart`, `lib/screens/profile_screen.dart`, `lib/main.dart`, `lib/state/bloom_app_state.dart`):
  - **Direct Continue Reviewing & Unfinished Module Reader:** Extracted shared `showStudyModuleReader(...)` with duplicate-sheet guard, live bookmark toggle (no longer closes the reader), scroll-offset restoration, and `lastOpenedModuleId` tracking so Home's **Continue Reviewing** and **Unfinished Module** recommendations open the exact reviewer directly.
  - **Interactive Widget Preview `"Open App"`:** Wired `"Open App"` inside the in-app **Today's Mini Drill** Live Preview to navigate cleanly back to the Home Dashboard without stacking routes.
  - Added rapid-tap duplicate-route debounce in `BloomMainShell` and Test 11 in `test/widget_test.dart`.
- **Hardened Android Notification Reliability** (`BloomReminderReceiver.kt`, `AndroidManifest.xml`, `lib/main.dart`):
  - Switched from `setInexactRepeating` to self-chaining `setAndAllowWhileIdle` for reliable Doze-mode delivery without restricted exact-alarm permissions.
  - Added `RECEIVE_BOOT_COMPLETED` and native schedule persistence so daily study reminders automatically reschedule after phone reboots, app updates (`MY_PACKAGE_REPLACED`), clock changes (`TIME_SET`), timezone shifts (`TIMEZONE_CHANGED`), and app launches.
- **Complete SM-2 Spaced Repetition Cloud Synchronization** (`bloom_lpt_sm2_cloud_sync` migration, `lpt_study_algorithm.dart`, `supabase_sync_service.dart`, `bloom_app_state.dart`):
  - Extended `public.user_question_states` with `repetitions`, `interval_days`, `ease_factor`, `lapses`, `last_attempt_at`, validation constraints, and `(user_id, next_review_at)` index while preserving existing RLS policies.
  - Added `QuestionStateSyncPayload`, batched `upsertQuestionStatesBatch(...)` (`onConflict: user_id,question_id`), offline dirty queue (`dirtyQuestionStateIds`), safe local-to-cloud migration (`sm2CloudMigrated`), and deterministic pull-first conflict resolution (`QuestionMemoryState.resolveConflict`).
  - Added Test 12 in `test/widget_test.dart` covering Scenarios A–F (same device, cross-device restore, offline sync, multi-account isolation, legacy migration, and conflict resolution).
- **Expanded PRC LET Question Bank to 502 Validated Questions** (`lib/data/expanded/*.dart`, `lib/data/lpt_content_bank.dart`, `supabase/seed_lpt_questions.sql`, `tool/export_lpt_questions_sql.dart`, `lib/services/supabase_sync_service.dart`, `lib/screens/quiz_hub_screen.dart`):
  - Added 435 original, validated, board-style PRC LET questions while preserving all 67 existing items: **150 ProfEd** (30 per PRC TOS cluster × 5), **100 GenEd** (20 per GenEd subject × 5), and **252 Secondary Majors** (28 per major × 9).
  - Seeded all 502 questions idempotently (`ON CONFLICT (id) DO NOTHING`) into Supabase `public.lpt_questions` and scoped remote CMS queries by active track/major so unrelated specializations are never downloaded.
  - Upgraded `QuizHubScreen` Mock Examination to cap at 150 items, guarantee zero duplicates, and transparently display exact PRC-weighted item counts & breakdowns (`60 GenEd • 90 ProfEd` for BEEd; `14 GenEd • 28 ProfEd • 28 Major` for BSEd).
  - Added automated question bank validator suite (`test/question_bank_validation_test.dart`).
- **Silent Adaptive Device Performance Tiering & 2 GB RAM Optimizations** (`MainActivity.kt`, `lib/services/device_performance_service.dart`, `lib/main.dart`, `lib/screens/quiz_result_screen.dart`, `lib/screens/quiz_screen.dart`, `lib/state/bloom_app_state.dart`, `test/device_performance_test.dart`):
  - Added silent, zero-permission on-device Android hardware detection (`getDeviceSpecs`: total RAM, `isLowRamDevice`, CPU cores, SDK level) that auto-tunes Flutter `ImageCache` limits (`15 MB / 30 MB / 60 MB`), list pre-render distance (`scrollCacheExtent`), and storage write debounce into **Lite**, **Balanced**, and **High** tiers with zero UI changes.
  - Wired `WidgetsBindingObserver.didHaveMemoryPressure()` to immediately clear image and runtime caches before Android can terminate the app mid-exam, plus lifecycle pause save flushing (`flushPendingSave()`).
  - Converted `QuizResultScreen` Answer Explanations to a lazy `CustomScrollView` + `SliverList.builder` (eliminates frame freezes & RAM spikes after 70–150 item Mock Exams), isolated the 1-second `PracticeQuizScreen` countdown timer into `ValueNotifier<int>` + `ValueListenableBuilder`, and upgraded `BloomAppState` with a keyed 502-question cache, O(1) ID lookup map, and debounced background disk saves.
