# Daisies&Drills: Bloom LPT — Complete App Summary (AI & Developer Reference)

> **Purpose of this document:** A complete, 100% up-to-date architectural, UI, feature, backend, and product specification of **Daisies&Drills: Bloom LPT**. Any engineer or AI assistant can read this file to understand every screen, widget, state flow, database table, design constraint, and opportunity for improvement.

**App Name:** `Daisies&Drills` (*Bloom LPT*)  
**Version:** `1.0.0+1`  
**Platform:** Flutter `3.50.1` / Dart `3.14.0` (Android primary; iOS/Web compatible)  
**Backend:** Supabase (`Bloom-LPT`, project ref `zeropjxksxjpdgfddxiq`, region `ap-southeast-1` Singapore)  
**Repository:** https://github.com/JustNathan25/daisies-and-drills-bloom-lpt  
**Design Source of Truth:** Google Stitch — *Bloom LPT Review App* (`4099168017125731210`)  
**Last Updated:** 2026-12-06

---

## 1. Product Overview & Core Philosophy

**Daisies&Drills: Bloom LPT** is an offline-first, mobile-first review companion for **Philippine Licensure Examination for Professional Teachers (LET / BLEPT)** candidates.

### Core Principles
- **Zero fake / static data:** Every new learner starts at zero progress. Community feeds, activity posts, streaks, readiness ratings, and settings are 100% live and persisted.
- **Offline-first by design:** All **435 LPT questions** and **19 PRC-aligned study reviewers** are bundled locally inside the app so reviewees can study anywhere on weak or zero mobile data, with automatic two-way sync to Supabase when online.
- **PRC-accurate exam modeling:** Tracks official PRC LET weights (**Elementary BEEd:** 40% GenEd / 60% ProfEd; **Secondary BSEd:** 20% GenEd / 40% ProfEd / 40% Major), 75% passing benchmark, and the 50% subject floor rule.
- **Low-RAM & budget-Android friendly:** Lazy-instantiated tabs, `DevicePerformanceService` memory tiering, image cache caps, `Reduced Motion` toggle, and cursor-paginated text-only community feeds.
- **Bilingual (English & Natural Filipino/Tagalog):** Live `EN` / `FIL` switcher in Settings with natural, grammatically checked Filipino copy across every screen.

---

## 2. Branding & Design System (`lib/theme/bloom_theme.dart`)

Aesthetic: **Modern Minimalism with Friendly Craft** — warm study-notebook paper surfaces paired with Sunflower Yellow highlights and Espresso ink.

### Color Tokens
- **Primary (Sunflower Yellow):** `#FFC815` (`onPrimary: #251A00`, `primaryContainer: #FFEFD0`, `onPrimaryContainer: #3E2E00`)
- **Secondary (Logo Espresso):** `#3A1D0C` (`onSecondary: #FFFFFF`, `secondaryContainer: #FFEDE6`, `onSecondaryContainer: #2F1405`)
- **Light Surfaces:** `#FEFCF7` (paper-white canvas), `#FFFFFF` (cards), `#F9F7F2` (low container), `#F2F1EC` (track/recessed), `#E4E2DD` (`1px` warm outline)
- **Dark Mode Surfaces (Warm Espresso):** `#171411` (canvas), `#211D18` (cards), `#2A241E` (low/header), `#322B24` (container), `#F5F1EA` (ink), `#C5BDB2` (muted ink), `#3D352D` (outline)
- **Semantic Status:** Leaf Green `#2B5000` (`#D1FFA2` container) for correct/mastery/passed; Crimson `#BA1A1A` (`#FFDAD6` container) for incorrect/errors/below-50% floor.

### Typography (`google_fonts`)
- **Headings, Titles, Labels:** `Instrument Sans` (`displayLgMobile: 28`, `headlineLg: 24`, `headlineMd: 20`, `titleLg: 17`, `titleMd: 15`, `labelLg: 14`, `labelMd: 12`, `labelSm: 11`)
- **Body Copy & Quiz Options:** `Alata` (`bodyLg: 16`, `bodyMd: 14`)
- **Metrics, Scores, Timers & Counters:** `Source Code Pro` with `tabular-nums` (`metricLg: 24`, `metricMd: 15`)

### Layout & Shared UI Primitives (`lib/widgets/bloom_components.dart`)
- **Responsive Tablet Centering:** All primary screens constrain content to `maxWidth: 720` centered horizontally.
- **`BloomLivelyHeader`:** Curved (`20px` bottom radius) Sunflower Yellow hero header with subtle translucent botanical orbs in Light Mode; adapts to warm deep espresso (`#2A241E`) in Dark Mode.
- **`BloomTopHeader`:** Circular official logo (`assets/images/app_logo.jpg`), `Daisies&Drills / Bloom LPT` wordmark (or offline/preview status), tappable **Streak Pill** (opens 7-Day Streak bottom sheet), and circular Profile button.
- **`BloomBottomNavBar` (Clean Pro 5-Tab Bar):** Fixed bottom bar shared across all 5 main tabs (`Home`, `Learn`, **raised center circular Sunflower Daisy `Bloom` button**, `Practice`, `Profile`) with custom-painted 8-petal white/espresso daisy emblem and full hit-testing over the raised overhang.

---

## 3. Complete Screen-by-Screen UI & Feature Map

### 3.1 Intro Splash Screen (`lib/screens/splash_screen.dart`)
- Full-screen warm paper-white canvas with centered Bloom LPT circular emblem, brand title, and tagline.
- **Real startup loading bar** driven by `_bootstrapApp()` in `lib/main.dart` (loads local storage → syncs pending widget answers → schedules reminders → checks connectivity → auto-transitions into Auth or Main Shell).
- *Intentional design rule:* No manual "Enter Study Hub" or "Replay" buttons.

### 3.2 Authentication (`lib/screens/auth_screen.dart`)
- Lively Sunflower header + **Live Community Learner Count pill** (fetched via `public.get_learner_count()` RPC in Supabase).
- Segmented **Sign In / Create Account** card:
  - **Silent validation rules (no visible char counters):** Full name silently capped at 36 chars; email silently capped at 40 chars with supported email domain validation; strong password validation (8+ chars, 1 uppercase, 1 supported symbol).
  - **Verify-Later & Email Confirmation Flow:** Supports both immediate sign-in (currently enabled via `SupabaseConfig.requireEmailConfirmation = false` testing flag while keeping full OTP/confirmation code intact) and **Verify Later** persistent sessions.
  - **Dedicated Change Email step** (`_AuthStep.changeEmail`) and **6-digit OTP / Confirmation link** screen (`supabase/email_templates/confirm_signup.html` branded HTML template ready for Brevo Custom SMTP).
  - **Sample Preview mode** option to explore before signing up.

### 3.3 First-Run PRC Onboarding Survey (`lib/screens/onboarding_screen.dart`)
- 5-step guided setup capturing:
  1. Philippine Education Course (`BEED`, `BSED`, `BECED`, `BTLED`)
  2. PRC Exam Level (`Elementary` vs `Secondary`) & **Area of Specialization** (for Secondary: English, Filipino, Mathematics, Biological Science, Physical Science, Social Studies, Values Education, MAPEH, TLE/TVTEd)
  3. Target PRC LET Exam Date (powers exam countdown)
  4. Preferred Study Style (`guided`, `timed`, `mixed`) & Daily Goal
- **One-time-only guarantee:** Tracked per account via `bloom_lpt_completed_surveys_v1`, and `signInWithEmail()` marks onboarding complete so returning users never see the survey again on sign-in.

### 3.4 Tab 0 — Home Dashboard (Clean Pro) (`lib/screens/home_screen.dart`)
Follows Google Stitch **`Home Dashboard (Clean Pro)`**:
1. **Refined Sunflower Header + Overlapping Unified Card** (using a zero-clip `Stack` + `Positioned(bottom: 84)` backdrop):
   - Brand lockup, Streak pill, Profile button, personalized greeting, and exam countdown + track summary.
   - **Unified Daily Study Goal & 3-Column Metrics Card:** Target icon, `Daily Study Goal`, `answered / goal` pill, progress bar, remaining-questions prompt, and an integrated 3-column metrics strip (**Questions | Accuracy | Coverage** — tapping opens **My Progress**).
2. **Contextual Banners (Progressive Disclosure):** Slim **Offline Mode** indicator with `Retry` (only when offline) and **Sample Preview** sign-up banner (only in preview mode).
3. **Up Next Section:**
   - **Smart Recommended Action Card** (`Recommended • ~X min`): Dynamically picks the highest-impact next task (Review Missed Questions → Spaced Repetition Due → Unfinished Module → Neglected Subject → Quick Starter Drill) with 1-tap launch.
   - **Continue Reviewing Compact Row:** Resumes an unfinished quiz draft (`InProgressQuizDraft`) if one exists, otherwise jumps straight into the current/next study reviewer with % progress.
4. **Quick Access 2×2 Grid:**
   - **Study Library** (`19 review notes`) → switches to Tab 1 (`Learn`)
   - **Practice Quiz** (highlighted solid `#FFC815` icon) → switches to Tab 3 (`Practice` mode)
   - **Mock Exam** (`Timed 150-item`) → switches to Tab 3 pre-selected to **Mock Examination**
   - **Bloom Feed** (`Tips & threads`) → switches to Tab 2 (`Bloom Community`)

### 3.5 Tab 1 — Study Materials Library (`lib/screens/materials_screen.dart`)
- Lively header, live search input, and subject filter chips (`All`, `ProfEd`, `GenEd`, `Major`).
- **Continue Reading** hero card + full list of **19 PRC-aligned reviewers** with TOS weights, reading progress bars, and bookmark icons.
- **Interactive Module Reader Sheet (`showStudyModuleReader`):** Structured PRC key notes, bookmark toggle, reading progress tracking, **Mark Completed**, and a direct **`Drill <Subject Area>`** button to practice matching questions immediately.

### 3.6 Tab 2 — Bloom Community (`lib/screens/community_screen.dart`, `lib/services/community_service.dart`)
Follows Google Stitch **`Bloom Community Feed`** — **100% live, text-only, zero static/fake posts**:
- **Lively Sunflower Header** + **Overlapping Quick Post Composer** (initials avatar, 600-char text-only composer, right-aligned **Post** button; zero image uploads for ultra-low Supabase egress and easy moderation).
- **Latest Threads + Topic Filter Chips:** `All`, `ProfEd`, `GenEd`, `Major`, `Drill Win`.
- **Cursor-Based Infinite Scroll Optimization:** Loads only **10 posts per page** (`created_at < cursor`, `limit(pageSize + 1)` to detect `hasMore` without `COUNT(*)`), automatically fetching the next 10 when scrolling within 320px of the bottom + pull-to-refresh.
- **Interactive Thread Cards:**
  - Author avatar/name/track/relative timestamp, topic pill, optional **Drill Win** score card, and `⋮` menu (**Delete** for own posts, **Report Post** for others).
  - **Custom 8-Petal Daisy Flower Reaction Button:** Turns Sunflower Yellow (`#FFC815`) with `#3A1D0C` outline on tap with optimistic UI & automatic rollback on error.
  - **Lazy-Loaded Reddit-Style Nested Comment Threads:** Comments are only fetched from Supabase when a user taps the thread icon. Supports top-level comments, indented nested replies with yellow thread line, `OP` badges, Daisy likes on comments, and inline reply input.
  - **Share/Copy** button copies formatted thread text to clipboard.

### 3.7 Tab 3 — Practice Hub, Active Quiz & Quiz Results
- **Practice Hub (`lib/screens/quiz_hub_screen.dart`):**
  - 3 Mode Switcher: **Practice Mode** (untimed + instant rationale), **Timed Drill** (configurable timer), and **PRC Mock Examination** (official PRC subject distribution + configurable timer).
  - **Build Your Own Drill:** Interactive customizer filtering by Subject, Question Status (`All`, `Unseen`, `Missed`, `Bookmarked`), Difficulty/Bloom Level, and Length.
  - **Category Drills** & **PRC TOS Topic Chips** + Missed/Bookmarked quick drills.
- **Active Quiz Screen (`lib/screens/quiz_screen.dart`):**
  - Compact lively header with progress counter (`tabular-nums`), progress bar, timer (in timed/mock modes with crimson warning under 1 min & auto-submit), **Bookmark** toggle, **Report Question** flag icon (`lib/widgets/report_question_sheet.dart` → writes to `public.question_reports`), and **Question Navigator Grid**.
  - Auto-saves `InProgressQuizDraft` so users can resume unfinished quizzes from Home.
  - Instant answer rationale card (when enabled in Practice mode) with Leaf Green / Crimson visual states.
- **Quiz & Exam Result Screen (`lib/screens/quiz_result_screen.dart`):**
  - **75% PRC Passing Benchmark** status + **50% Floor Rule** alert.
  - **2-Retake & Review Lock Policy:** Up to 2 retakes; opening full Answer Review locks further retakes.
  - **Share Result to Profile:** Modal composer that posts the score milestone directly to the user's Profile Activity feed (`ProfileActivityPost`).
  - **1-Tap Read Matching Reviewer:** Each missed question includes a direct pill button that opens the exact matching PRC study module reader.

### 3.8 Tab 4 — Profile Dashboard (Instagram-Style) (`lib/screens/profile_screen.dart`)
Follows Google Stitch **`Profile Page (Social Style)`**:
- Clean sticky top bar with tappable **Streak Pill** and single **Settings Gear** icon *(no `@handle`, no duplicate Settings button)*.
- **Cover Photo Banner** (uploadable/removable from gallery via `image_picker`) with Exam Batch pill.
- **Circular Profile Avatar** (uploadable/removable via `image_picker`, falls back to initials) + verified check + 3 live stat counters (**Drills | Accuracy | Streak**, tapping stats opens **My Progress**).
- Learner name, PRC track summary, editable bio, and 2 actions: **Edit Profile** (`_EditProfileSheet` stateful modal for name, bio, avatar, cover) & **Share Progress** (copies formatted summary).
- **Featured Achievements (strictly max 3):** Customizable pinned milestone showcase selected from 6 live badges (`First Bloom`, `3-Day Streak`, `Early Bird`, `Passing Pace`, `Mock Ready`, `Bookworm`).
- **3 Live Profile Tabs:**
  - **Activity:** Shared quiz milestone posts (deletable) + recent completed drills.
  - **Badges:** Full milestone grid with live unlock progress.
  - **Saved:** Bookmarked Questions (1-tap review drill) + Saved Reviewers (1-tap open reader).

### 3.9 Pushed Screens
- **Settings Dashboard (`lib/screens/settings_screen.dart`):** 100% live & persisted settings *(Reset All Progress intentionally removed)*:
  - **Exam & Study Setup:** Education Track & Major sheet, Target LPT Schedule date picker, **Daily Drill Goal** live stepper (`5–100` questions/day).
  - **Quiz & Home Widget:** Instant Answer Rationale toggle, Daily Study Reminder toggle + Time Picker + **Send Test Pop-up**, **Home & Lock Screen Widgets** configurator (`lib/screens/widget_settings_screen.dart`).
  - **Appearance & Accessibility:** Dark Mode toggle, Text Size slider/presets, Language (`EN` / `FIL`), Reduced Motion toggle.
  - **Cloud, Offline & App Updates:** Live Cloud Sync status + manual Sync Now, **Check for App Updates** (queries GitHub Releases API `JustNathan25/daisies-and-drills-bloom-lpt/releases/latest` and opens APK download).
  - **Account:** Signed-in email/session display and Log Out (wipes local preferences cleanly).
- **My Progress (`lib/screens/progress_screen.dart`):** Accessed from Home's 3-column metrics strip and Profile stats. Displays real PRC Weighted Readiness %, 50% Floor Alert, per-subject mastery bars, **Drill Weakest Topic** CTA, and session history.

---

## 4. Native Android Features (`android/` & `lib/services/home_widget_bridge.dart`)

- **Compact 4×2 Interactive Daily Mini Drill Home Widget (`BloomDailyQuizWidgetProvider`):**
  - Displays a live LPT question directly on the Android home screen with 4 tappable answer choices.
  - Instant right/wrong visual reveal + encouraging cheer message, **auto-advances to next question after 5 seconds**, plus a manual **`Next →`** button and 5-question built-in fallback pool.
  - Answers tapped on the widget sync back into `BloomAppState` (daily goal, streak, accuracy) on next app launch/resume.
- **Motivation Quote Home Widget** + **Daily Study Reminder Notifications** (scheduled via Android AlarmManager + `POST_NOTIFICATIONS` runtime permission prompt).

---

## 5. Study Engine & Content Catalog

### Bundled Offline Content (`lib/data/`)
- **435 Total Questions (`LptQuestion`):**
  - `profed_gened_questions.dart` + `expanded/profed_expanded_questions.dart` + `expanded/gened_expanded_questions.dart`
  - `major_questions.dart` + `expanded/majors_lang_math_questions.dart` + `expanded/majors_sci_soc_questions.dart` + `expanded/majors_val_mapeh_tle_questions.dart` (covering all 9 Secondary Majors)
  - Plus runtime merging of remote CMS questions from Supabase (`cmsQuestions`).
- **19 PRC-Aligned Study Modules (`StudyModule`):** 5 ProfEd TOS clusters, 5 GenEd cores, and 9 Secondary Majorship reviewers.

### Adaptive Learning Algorithms (`lib/services/lpt_study_algorithm.dart`, `lib/state/bloom_app_state.dart`)
- **SM-2 Spaced Repetition (`QuestionMemoryState`):** Tracks `repetitions`, `intervalDays`, `easeFactor`, `lapses`, and `nextReviewAt` per question.
- **Exam Phase Engine (`ExamStudyPhase`):** Adjusts recommendations based on `daysUntilExam` (Foundation → Reinforcement → Final Crunch).
- **Calendar Streak Engine:** Increments once per calendar day on first drill or reviewer read; reconciles on launch, resume, and sync; resets current streak on missed full day while preserving `bestStreakDays`.

---

## 6. Supabase Backend, Security & Free-Tier Scaling

### Postgres Tables & Migrations (`supabase/migrations/`)
1. **Core User Sync Tables:**
   - `public.user_profiles` — learner profile, PRC level/major, exam date, streak dates, drills completed
   - `public.user_quiz_sessions` — deduplicated drill/mock exam history
   - `public.user_question_states` — bookmarks, incorrect flags, SM-2 memory fields
   - `public.user_module_progress` — reviewer reading progress & saved flags
2. **`20261205_security_rls_hardening.sql`:** Strict RLS (`TO authenticated`, `(select auth.uid()) = user_id`) across all user tables.
3. **`20261205_public_learner_count.sql`:** Security-definer RPC returning aggregate learner count for the Auth screen pill without exposing user rows.
4. **`20261205_question_reports.sql`:** `public.question_reports` table for in-app question issue reporting (insert-only for authenticated users).
5. **`20261206_bloom_community.sql`:**
   - `community_posts`, `community_comments`, `community_post_likes`, `community_comment_likes`, `community_reports`
   - Composite indexes `(created_at desc)` and `(topic, created_at desc)` for cursor pagination
   - Automatic trigger functions maintaining `likes_count` and `comments_count`
   - Strict RLS (authenticated users can only create/delete their own posts, comments, likes, and submit reports).

### Security Hardening (`docs/SECURITY_HARDENING_AUDIT.md`)
- Session tokens stored in encrypted hardware-backed storage via `flutter_secure_storage` (`SecureSupabaseLocalStorage` with `encryptedSharedPreferences: true`, `resetOnError: true`).
- Release-mode log suppression (`!kReleaseMode`), PostgREST `.or()` filter sanitization, full `SharedPreferences` wipe on sign-out, Android `usesCleartextTraffic="false"` and `allowBackup="false"`.
- Signed & obfuscated release APK build configured via gitignored `android/key.properties` + `android/app/bloom-lpt-release.jks`.

### Free-Tier Capacity Estimate
Because questions/reviewers are bundled offline and Bloom Community is text-only with 10-item cursor pagination and lazy-loaded comments, the **\$0 Supabase Free Tier** (50,000 MAU, 500 MB DB, 5 GB egress) comfortably supports **~3,000–15,000 monthly active learners** (with Brevo free Custom SMTP handling 300 verification emails/day).

---

## 7. Project File Map

```text
lib/
├── main.dart                              # Entry, bootstrap, Auth/Onboarding gate, 5-tab Clean Pro shell
├── config/supabase_config.dart            # Supabase URL, publishableKey, requireEmailConfirmation flag
├── theme/bloom_theme.dart                 # Light & Dark tokens, typography, spacing, radius
├── models/bloom_models.dart               # Core models (Question, Module, Session, Draft, ActivityPost)
├── data/
│   ├── lpt_content_bank.dart              # 19 PRC reviewers + combined 435-item question bank
│   ├── profed_gened_questions.dart        # Core ProfEd & GenEd questions
│   ├── major_questions.dart               # Core Secondary Major questions
│   └── expanded/                          # Expanded GenEd, ProfEd & 9-Major question banks
├── services/
│   ├── community_service.dart             # Cursor-paginated Bloom Community Supabase API
│   ├── supabase_sync_service.dart         # Supabase Auth, CMS fetch & two-way cloud sync
│   ├── secure_supabase_storage.dart       # flutter_secure_storage adapter for auth tokens
│   ├── lpt_study_algorithm.dart           # SM-2 spaced repetition & daily study recommender
│   ├── home_widget_bridge.dart            # Android home widget & reminder notification channel
│   ├── device_performance_service.dart    # RAM/CPU tiering & image cache tuning
│   └── connectivity_probe*.dart           # Platform-safe online/offline probe
├── state/bloom_app_state.dart             # Central ChangeNotifier state, persistence, sync & streak engine
├── widgets/
│   ├── bloom_components.dart              # Clean Pro 5-tab nav bar + Daisy button, LivelyHeader, Cards, Streak Sheet
│   └── report_question_sheet.dart         # In-app question issue reporter modal
└── screens/
    ├── splash_screen.dart                 # Real startup loading bar splash
    ├── auth_screen.dart                   # Sign In/Up, live learner count, Verify Later, Change Email, OTP
    ├── onboarding_screen.dart             # 5-step one-time PRC onboarding survey
    ├── home_screen.dart                   # Clean Pro Home Dashboard
    ├── materials_screen.dart              # Study Materials Library + Interactive Reader
    ├── community_screen.dart              # Live text-only Bloom Community with infinite scroll & nested threads
    ├── quiz_hub_screen.dart               # Practice / Timed / Mock Exam hub + Build Your Own Drill
    ├── quiz_screen.dart                   # Active Quiz engine (rationale, timer, bookmark, report, navigator)
    ├── quiz_result_screen.dart            # 75%/50% PRC result, 2-retake lock, Share to Profile, Read Reviewer
    ├── progress_screen.dart               # PRC Weighted Readiness, subject mastery, weakest topic drill
    ├── profile_screen.dart                # Instagram-style Profile (cover/avatar, bio, max-3 badges, tabs)
    ├── settings_screen.dart               # 100% live Settings + GitHub Releases update checker
    └── widget_settings_screen.dart        # Android Home Widget configuration screen
```

---

## 8. Product Constraints & High-Impact Opportunities (For Future AI Suggestions)

### Explicit Product Constraints (Do Not Violate)
- **No iOS `.ipa` CI builds** for now (GitHub Actions macOS billing lock).
- **No `Reset All Progress`** in Settings; **no `@handle`** beside the Profile back button; **no visible character counters** on Auth inputs.
- **Keep Bloom Community text-only** (no image uploads in community posts to protect free-tier egress and moderation simplicity).
- **Keep OTP / Email Confirmation code intact** (`SupabaseConfig.requireEmailConfirmation = false` is a temporary testing toggle until Brevo Custom SMTP is connected).
- **Zero static/fake posts or non-functional settings.**

### High-Impact Next Opportunities
1. **Cloud Persistence for Onboarding & Profile Extras:** Sync `onboarding_completed`, `profile_bio`, `featured_milestone_ids`, and `profile_activity_posts` to `public.user_profiles` so uninstalling/reinstalling on a new device preserves everything seamlessly.
2. **Share Quiz Result Directly to Bloom Community (`Drill Win`):** Add a 1-tap **"Share Drill Win to Community"** option alongside "Share to Profile" on `quiz_result_screen.dart` (the `community_posts` table and `Drill Win` score card UI already support `quiz_title` + `quiz_score_label`!).
3. **Community Engagement Polish:** Add comment deletion for own comments, community post search, or a "My Posts" filter in Profile → Activity.
4. **Spaced Repetition Dedicated Queue UI:** Surface a visible "Due for Review Today (N)" badge on Practice Hub & Home leveraging the already-implemented SM-2 engine.
5. **Publish Signed Release `v1.0.0` on GitHub Releases:** Rebuild the signed obfuscated APK with the latest commits and publish `v1.0.0` so **Settings → Check for App Updates** works live for testers.
6. **Connect Brevo Custom SMTP + Flip `requireEmailConfirmation = true`:** Enables 300 free branded verification emails/day using `supabase/email_templates/confirm_signup.html`.
7. **Admin Web Portal (PWA):** Optional companion web dashboard for managing CMS questions, reviewing `question_reports`, and moderating `community_reports`.
