# Daisies&Drills: Bloom LPT — Complete App Summary

**App Name:** `Daisies&Drills` (*Bloom LPT*)  
**Platform:** Flutter 3.50.1 / Dart 3.14.0 (Android, iOS, Web)  
**Backend:** Supabase (`Bloom-LPT`, region `ap-southeast-1` Singapore)  
**Repository:** https://github.com/JustNathan25/daisies-and-drills-bloom-lpt  
**Design Source of Truth:** Google Stitch — *Bloom LPT Review App*  
**Last Updated:** 2026-12-03

---

## 1. What the App Is

**Daisies&Drills: Bloom LPT** is a consumer-ready, mobile-first **Philippine Licensure Examination for Professional Teachers (LET / BLEPT)** review companion. Every new learner starts completely from scratch (zero pre-filled mock data), creates a verified Supabase account, configures their official PRC exam track, studies structured PRC-aligned reviewers, practices with interactive drills and timed mock exams, and tracks their real weighted readiness and daily study streak across devices.

---

## 2. Branding & Design System (Google Stitch)

- **Official Emblem & Launcher Icons:** Custom circular *Daisies & Drills: Bloom LPT* logo (`assets/images/app_logo.jpg`) generated into Android adaptive & legacy mipmap icons, iOS AppIcons, and Web icons via `flutter_launcher_icons`, and displayed on the Intro Splash Screen and Top Brand Header.
- **Color Palette (`lib/theme/bloom_theme.dart`):**
  - **Primary (Sunflower Yellow):** `#FFC815` (`on-primary: #251A00`, container: `#FFEFD0`)
  - **Secondary (Logo Espresso):** `#3A1D0C` (`on-secondary: #FFFFFF`)
  - **Surfaces:** Warm Paper-White `#FEFCF7` page background, Pure White `#FFFFFF` cards, `#F2F1EC` recessed tracks, `#E4E2DD` `1px` warm borders
  - **Semantic Status:** Leaf Green `#2B5000` (correct / mastery / passed), Crimson `#BA1A1A` (incorrect / below 50% PRC floor)
- **Typography (`google_fonts`):**
  - Headings & Labels: **Instrument Sans**
  - Body Copy & Choices: **Alata**
  - Scores, Timers & Counters: **Source Code Pro** (`tabular-nums`)

---

## 3. Complete User Journey & Screens

### 3.1 Intro Splash Screen (`lib/screens/splash_screen.dart`)
- Displays the circular **Daisies & Drills: Bloom LPT** emblem, tagline (*"Grow your confidence and master every LPT drill, one question at a time."*), animated progress bar, **Replay** button, and **Enter Study Hub** CTA.

### 3.2 Mandatory Authentication & Email Confirmation (`lib/screens/auth_screen.dart`)
- **No Guest Mode:** Every learner must sign up or sign in with Supabase Auth before entering the app.
- **Create Account:** Email + Password (≥6 chars) + Confirm Password → triggers Supabase confirmation email.
- **Email Confirmation Screen:**
  - Works out of the box on **Supabase Free Tier** via the default confirmation email link + **"I've Confirmed — Continue"** button.
  - Also includes an optional **6-digit OTP code** verification card (`verifyOTP` with `OtpType.signup`) and **Resend Confirmation Email** button.
- **Sign In:** Automatically catches unconfirmed accounts and routes them to the confirmation step.

### 3.3 First-Run PRC Onboarding (`lib/screens/onboarding_screen.dart`)
- Captures real learner details on first login:
  - **Learner Name** (optional, defaults to *Future Teacher*)
  - **PRC LET Level:**
    - **Elementary (BEEd):** `GenEd 40% • ProfEd 60%`
    - **Secondary (BSEd):** `GenEd 20% • ProfEd 40% • Major 40%`
  - **Area of Specialization (Major)** *(for Secondary)*: English, Filipino, Mathematics, Biological Science, Physical Science, Social Studies, Values Education, MAPEH, or TLE / TVTEd
  - **Target PRC LET Exam Date** (powers the live exam countdown)

### 3.4 Main App — 5-Tab Bottom Navigation (`lib/main.dart`, `lib/widgets/bloom_components.dart`)
1. **Home (`lib/screens/home_screen.dart`):**
   - Top brand header with live tappable **Daily Streak pill**
   - Personalized greeting, live **LPT Exam Countdown**, and active PRC track summary
   - **Study Progress Card:** PRC weighted readiness %, drills completed (`0 / 150` at start), average drill score, and **Start First Daily Drill** CTA
   - **2×2 Study Hub:** *Study Materials*, *Practice Quiz*, *Mock Examination*, and *My Progress*
   - **Quick Review:** Live counts and one-tap drills for *Review Incorrect Answers* and *Bookmarked Questions*
2. **Review (`lib/screens/materials_screen.dart`):**
   - Search bar + subject filter chips (`All`, `ProfEd`, `GenEd`, and `Specialization` for Secondary)
   - **Recommended / Continue Reading Card** with progress bar and **Start / Resume Reviewer** CTA
   - **All Modules List** with PRC TOS weight labels, page counts, and reading status
   - **Interactive Module Reader Sheet:** High-yield PRC key notes, bookmark toggle, **Mark Module Completed**, and a direct **`Drill <Subject Area>`** button to practice questions on that exact topic immediately
3. **Quiz (`lib/screens/quiz_hub_screen.dart`, `lib/screens/quiz_screen.dart`, `lib/screens/quiz_result_screen.dart`):**
   - **Drill Length Selector:** `5`, `10`, `15`, or `All` items
   - **Daily Mixed Drill**, **Practice by Subject** (`ProfEd`, `GenEd`, `Major: <Selected Major>`), **Drill by PRC Subject Area (TOS)** chips, and **Timed LPT Mock Examination**
   - **Interactive Quiz Engine:**
     - **Practice Mode:** Toggleable **`Instant: ON / OFF`** feedback with immediate Leaf Green / Crimson states and PRC Rationale card
     - **Timed Mock Mode:** Real countdown timer (`60s` per item), crimson warning under `01:00`, auto-submit at `00:00`
     - **Previous / Next** buttons, **Question Navigator Grid** (`1..N` with answered/current/bookmark indicators), live **Bookmark** toggle, **Revised Bloom's Taxonomy** pill, and exit/unanswered confirmation dialogs
   - **Quiz & Exam Result Screen:**
     - **75% PRC Passing Benchmark** banner + **50% PRC Floor Rule** alert if score < 50%
     - Final percentage, item ratio, elapsed duration, and Correct / Incorrect breakdown
     - **Retake & Review Lock Policy:** Up to **2 retakes allowed** (`2 retakes left` → `1 retake left`); tapping **Review Quiz Result** unlocks full **Answer Review** (learner answer, correct answer, rationale) and **locks further retakes**
4. **Progress (`lib/screens/progress_screen.dart`):**
   - **Overall Readiness Card:** Real **PRC Weighted General Average** (`40/60` Elementary or `20/40/40` Secondary), **50% Floor Alert** banner if any subject drops below 50%, drills completed, average score, and **Drill Weakest Topic** CTA
   - **Subject Mastery Bars:** Individual progress bars per active PRC component with official exam weights
   - **Recent Sessions History:** Live log of completed drills & mock exams (with clean empty state before the first drill)
5. **Profile (`lib/screens/profile_screen.dart`):**
   - **Verified Cloud Account Card:** Displays signed-in Supabase email, **Sync Now**, and **Sign Out** (clears local cache and returns to AuthScreen)
   - Editable **Learner Name**, **PRC LET Exam Track & Major** switcher, **Target LPT Exam Date** picker, **PRC Passing Standard** summary, **Replay Intro Splash Screen**, and **Reset All Progress** (with confirmation dialog)

---

## 4. Official PRC LET Content Catalog (19 Reviewers & 67 Questions)

| Exam Component | PRC Subject Area / TOS Cluster | Weight | Reviewers | Questions |
| :--- | :--- | :--- | :---: | :---: |
| **ProfEd** | The Teaching Profession (RA 7836, RA 4670, Ethics, PPST) | 15% TOS | 1 | 4 |
| **ProfEd** | Curriculum, Methods & EdTech (Bloom's, UbD, Taba, TPACK) | 30% TOS | 1 | 4 |
| **ProfEd** | Child & Adolescent Learners (Piaget, Vygotsky, Erikson, Bronfenbrenner) | 20% TOS | 1 | 4 |
| **ProfEd** | Assessment of Learning (FOR/AS/OF, TOS, Validity, DepEd Order 8) | 15% TOS | 1 | 4 |
| **ProfEd** | Field Study & Teaching Internship (Action Research, Kounin, SF1–SF10) | 20% TOS | 1 | 4 |
| **GenEd** | English (Purposive Comm, Grammar, Figures of Speech, Phil. Lit.) | Core | 1 | 4 |
| **GenEd** | Filipino (Nang/Ng, Rin/Din, Antas ng Wika, Panitikang Pilipino) | Core | 1 | 4 |
| **GenEd** | Mathematics (Mean/Median, Percentages, Plane Geometry) | Core | 1 | 4 |
| **GenEd** | Science (Cell Biology, Stratosphere/Ozone, pH, Ecology) | Core | 1 | 4 |
| **GenEd** | Social Sciences & Ethics (Historical Criticism, RA 1425, 1987 Const., Ethics) | Core | 1 | 4 |
| **Specialization** | **9 Secondary Majors:** English, Filipino, Mathematics, Biological Science, Physical Science, Social Studies, Values Education, MAPEH, TLE / TVTEd *(auto-filtered to user's major)* | 40% LET (Sec.) | 9 (1/major) | 27 (3/major) |
| **Total** | | | **19** | **67** |

---

## 5. Daily Study Streak Engine

- Implemented in `lib/state/bloom_app_state.dart`, `lib/main.dart`, and `lib/widgets/bloom_components.dart`.
- **Rules:**
  - First completed drill or reviewer read of the day earns today's streak (`+1`).
  - Multiple study sessions on the same calendar day never double-count.
  - Consecutive calendar days increment `streakDays` and update `bestStreakDays`.
  - Automatically reconciles on app launch, cloud sync, and app resume (`WidgetsBindingObserver`): missing a full calendar day resets `streakDays` to `0` while preserving `bestStreakDays`.
- **UI:** Tapping the streak pill on any tab opens the **Daily Study Streak** sheet showing Current Streak, Best Streak, Done Today / Study Today badge, and a **Last 7 Days** activity dot calendar.

---

## 6. Supabase Backend & Security

- **Project:** `Bloom-LPT` (`zeropjxksxjpdgfddxiq`, `ap-southeast-1` Singapore)
- **Client Config:** `lib/config/supabase_config.dart` (uses modern `publishableKey`; no secret keys in client code)
- **Sync Service:** `lib/services/supabase_sync_service.dart` (offline-first `SharedPreferences` + automatic two-way cloud sync)
- **Postgres Tables (Migrations `bloom_lpt_initial_schema` & `bloom_lpt_streak_tracking`):**
  - `public.user_profiles` — Profile, PRC track/major, exam date, `streak_days`, `best_streak_days`, `last_study_date`, `study_dates[]`, `drills_completed`
  - `public.user_quiz_sessions` — Drill/mock exam history (`client_session_id`, scores, counts, timestamps)
  - `public.user_question_states` — Bookmarks and missed-item flags per question
  - `public.user_module_progress` — Reviewer reading progress (`0.0–1.0`) and saved status
- **Security:** Row-Level Security (RLS) enabled on all 4 tables with `TO authenticated` and `(select auth.uid()) = user_id` on `SELECT`, `INSERT`, `UPDATE` (`USING` + `WITH CHECK`), and `DELETE`. **Zero Supabase Security Advisor warnings.**

---

## 7. Project Structure & Verification

```text
lib/
├── main.dart                         # App entry, Supabase init, Auth/Onboarding gate, 5-tab shell
├── config/supabase_config.dart       # Supabase URL & publishable key
├── theme/bloom_theme.dart            # Google Stitch colors, typography, spacing, radius, motion
├── models/bloom_models.dart          # LptLevel, LptSubject, BloomLevel, Question, Module, Result
├── data/
│   ├── lpt_content_bank.dart         # 19 PRC reviewers + combined 67-item bank
│   ├── profed_gened_questions.dart   # 40 ProfEd & GenEd PRC TOS questions
│   └── major_questions.dart          # 27 Secondary Majorship questions (all 9 majors)
├── services/supabase_sync_service.dart # Supabase Auth (Email/OTP) & cloud persistence
├── state/bloom_app_state.dart        # Reactive state, PRC weighted scoring, calendar streak engine
├── widgets/bloom_components.dart     # Brand header + 7-day Streak Sheet, cards, buttons, bottom nav
└── screens/
    ├── splash_screen.dart            # Intro Splash Screen
    ├── auth_screen.dart              # Required Sign Up / Sign In + Email Confirmation
    ├── onboarding_screen.dart        # First-run PRC LET track & exam date setup
    ├── home_screen.dart              # Home Dashboard
    ├── materials_screen.dart         # Study Materials Library + Interactive Reader
    ├── quiz_hub_screen.dart          # Drill length, Subject quizzes, TOS chips, Mock Exam
    ├── quiz_screen.dart              # Practice Quiz (Instant Rationale) & Timed Mock Exam
    ├── quiz_result_screen.dart       # 75% Benchmark, 50% Floor alert, 2-Retake & Review Lock
    ├── progress_screen.dart          # PRC Weighted Readiness, Subject Mastery, Recent Sessions
    └── profile_screen.dart           # Verified Cloud Account, Track/Date settings, Reset Progress
```

- **Static Analysis:** `flutter analyze` → **0 issues**
- **Automated Tests (`test/widget_test.dart`):** **8/8 passing** (Auth gate with no Guest Mode, Onboarding → Zero-State Home, all 5 tabs, Module reading + streak activation, Practice Quiz Instant Rationale + Previous + Question Navigator + Review Lock, Retake 2→1 + 50% Floor alert, multi-day calendar streak increment/reset, and 7-Day Streak Sheet UI).
- **Running on Android Emulator (Windows):**
  ```powershell
  Start-Process "C:\Users\flicker\AppData\Local\Android\Sdk\emulator\emulator.exe" -ArgumentList "-avd medium_phone"
  cd C:\Users\flicker\DaisiesAndDrills
  flutter run -d emulator-5554
  ```
