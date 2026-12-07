# Daisies & Drills: Bloom LPT — New Account Experience Guide

A complete, step-by-step walkthrough of what a brand-new user sees, types, chooses, and experiences from the moment they open **Daisies & Drills: Bloom LPT** until they finish the interactive tutorial and start reviewing.

---

## High-Level Journey Overview

```mermaid
flowchart TD
    A["1. App Launch (Splash Screen)"] --> B["2. Account Creation (Sign Up / Google)"]
    B --> C{"Email Confirmation Required?"}
    C -- "Yes (when enabled)" --> D["2B. 6-Digit Email Verification"]
    C -- "No (current default) / Verified" --> E["3. Step 1: Animated Welcome + Nickname"]
    D --> E
    E --> G["4. Step 2: PRC LET Track & Major"]
    G --> H["5. Step 3: Warm-Up Exercise Intro"]
    H --> I["6. 5-Question PRC 2027 Warm-Up"]
    I --> J["7. Step 4: Warm-Up Score + Optional Share Story"]
    J --> K["8. Home Dashboard + 4-Step Feature Spotlight Tour"]
    K --> L["9. One-Time Study Reminders Approval (Android)"]
    L --> M["Ready to Review!"]
```

---

## 1. App Launch — Intro Splash Screen

When a new user opens the app for the first time, they see the branded splash screen while the app runs its real startup checks in the background. There are **no skip or manual buttons** — it advances automatically as soon as startup finishes.

### What the User Sees
- **Emblem:** Circular Daisies & Drills logo (`136×136`)
- **Title:** `Daisies & Drills`
- **Badge:** `Bloom LPT` (with daisy icon)
- **Tagline:** *"Grow your confidence and master every LPT drill, one question at a time."*
- **Live Progress Bar & Status Messages:**
  1. `15%` — *"Loading your study profile..."*
  2. `45%` — *"Preparing your daily drills..."*
  3. `70%` — *"Checking study reminders..."*
  4. `88%` — *"Checking connection..."*
  5. `100%` — *"Ready to bloom!"*

After a brief `280ms` pause (instant if Reduced Motion is enabled), the screen smoothly cross-fades to the **Sign In / Sign Up** screen.

---

## 2. Account Creation — Auth Screen

There is **no guest or preview mode**; every new learner signs up or signs in so their streaks, SM-2 spaced repetition, and progress can sync to their account.

### What the User Sees at the Top
- Circular app logo (`96×96`)
- **Heading:** `Ready to Bloom, Future LPT?`
- **Subtitle:**
  - On **Sign In** tab (default): *"Sign in and keep your daily LPT drill streak shining."*
  - On **Sign Up** tab: *"Join future Filipino teachers blooming one drill at a time."*
- **Live Community Pill:** Shows the real count of learners (e.g., `125 teachers drilling`) or falls back to `Bloom LPT • PRC LET Reviewer`.
- **Tab Switcher:** `Sign In` | `Sign Up`

### Choices & Fields on the **Sign Up** Tab

| Field | Placeholder | Rules & Validation Messages |
| :--- | :--- | :--- |
| **Full Name** | `Maria Clara Santos` | Required, max **36 characters**, auto-capitalizes words.<br>• Empty: *"Please enter your full name."*<br>• Too long: *"Please enter a shorter full name."* |
| **Email Address** | `mariaclara@gmail.com` | Required, max **254 characters**, no spaces, accepts **any valid email address** (any domain/provider).<br>• Invalid format: *"Please enter a valid email address."* |
| **Create Password** | `8+ chars, 1 uppercase & 1 symbol` | Required, no spaces, show/hide eye toggle.<br>• At least **8 characters**<br>• At least **1 uppercase letter** (`A–Z`)<br>• At least **1 supported symbol**: `! @ # $ % ^ & * ( ) - _ = + [ ] { } ; : , . ? /` |

### Action Buttons on Sign Up
1. **`Create Account`** *(Primary button — shows `"Creating account..."` while submitting)*
2. **`Continue with Google`** *(Outlined OAuth button below the `"or"` divider)*

---

## 2B. Email Verification (Conditional)

> **Current App Setting:** `SupabaseConfig.requireEmailConfirmation` is currently set to **`false`** for smooth testing. When `false`, new accounts bypass the OTP screen and enter onboarding immediately (via a Verify-Later session if Supabase hasn't issued an instant session yet).

When **email confirmation is turned ON** (`requireEmailConfirmation = true`), the user sees the **Confirm your email** screen:

### What the User Sees & Can Choose
- **Heading:** `Confirm your email`
- **Subtitle:** *"We sent a 6-digit verification code to `<user's email>`"*
- **6-Box Numeric Code Input:** Auto-advances on each digit and supports pasting a full 6-digit code.
- **Choices / Buttons:**
  1. **`Verify & Continue`** — Verifies the 6-digit code and enters onboarding.
  2. **`Confirmed via email link? Continue`** — Alternative if they clicked the confirmation link in their email inbox instead of typing the 6-digit code.
  3. **`Verify later`** — Lets them enter onboarding immediately and verify later.
  4. **`Resend code`** — Sends a fresh 6-digit code (*"New code sent to `<email>`"*).
  5. **`Use a different email address`** — Opens the **Enter a new email** form (`New Email Address` + **`Save & Send Code`**) if they made a typo during sign-up.

---

## 3. The 5-Stage New Account Onboarding

Once authenticated, every **brand-new account** goes through a guided, checkpoint-saved onboarding flow.
- It runs **once per account** (existing accounts logging back in skip straight to Home).
- There are **no Skip buttons** during the core setup — only sharing the final warm-up score to a Story is optional.
- **Resume Safety:** Every completed stage is saved locally. If the user closes the app mid-onboarding, they resume right where they left off (if closed in the middle of the 5-question warm-up, it cleanly restarts at the Warm-Up Intro so they aren't dropped mid-question).

---

### Stage 1 (Combined) — Animated Welcome + Learner Nickname *(Step 1 of 4)*
- **Smooth Two-Part Animation (`1.6s`, instant when Reduced Motion is ON):**
  1. **First (`0–700ms`):** The pulsing Sunflower Yellow aura, rotating 12-petal daisy ring, scaling Bloom LPT logo, `PRC LET 2027 COMPANION` badge, **`Welcome to Bloom LPT`**, and *"Grow your confidence one drill at a time."* bloom in smoothly at the top.
  2. **Right Below (`700–1600ms`):** The nickname card smoothly fades and glides up underneath the welcome message.
- **Nickname Card:**
  - **Heading:** `How should we call our future LPT?`
  - **Subtitle:** *"Enter your first name or favorite nickname (up to 24 characters)."*
  - **Input Field:**
    - Placeholder: `e.g., Maria, Ma'am Ana, Teacher Jay`
    - Auto-prefilled with their sign-up name if available.
    - Allows friendly nicknames (**letters, numbers, spaces, `.`, `'`, `-`, `_`**), max **24 characters**.
    - Empty validation error: *"Please enter your name or nickname."*
  - **Button:** **`Continue`**

---

### Stage 2 — Guided LET Degree Selection *(Step 2 of 4 — PRC Res. No. 2053(A), s. 2025)*
Shows **one question per screen** with smooth transitions, a Back button, and conditional branching so users only see questions relevant to their degree:

#### Step 2.1 — Select Degree *(9 options — prominent acronym + full name at ~60% opacity)*
1. **BEEd** — *Bachelor of Elementary Education*
2. **BECEd** — *Bachelor of Early Childhood Education*
3. **BSNEd** — *Bachelor of Special Needs Education*
4. **BSEd** — *Bachelor of Secondary Education*
5. **BPEd** — *Bachelor of Physical Education*
6. **BCAEd** — *Bachelor of Culture and Arts Education*
7. **BTLEd** — *Bachelor of Technology and Livelihood Education*
8. **BTVTEd** — *Bachelor of Technical-Vocational Teacher Education*
9. **Other / Not Sure** — *My degree is not listed or I am not sure yet*

#### Step 2.2 — Curriculum *(Shown ONLY for `BEEd`, `BSEd`, and `BTLEd`)*
- **Question:** `"Which curriculum did you graduate under?"`
- **Choices:** `Current Curriculum` | `Old Curriculum` | `Not Sure`
- *(Automatically skipped for `BECEd`, `BSNEd`, `BPEd`, `BCAEd`, `BTVTEd`, and `Other / Not Sure`.)*
- Selecting **`Not Sure`** never guesses a pathway — it flags the selection for clarification and assigns the safe `GenEd + ProfEd` core.

#### Step 2.3 — Major / Specialization *(Shown ONLY when applicable; never pre-selected)*
- **`BSEd` (Current Curriculum — 7 majors):** `English`, `Filipino`, `Mathematics`, `Biological Science`, `Physical Science`, `Social Studies`, `Values Education`
- **`BSEd` (Old Curriculum — 8 majors):** adds **`MAPEH`**
- **`BTLEd` (Current or Old Curriculum — 4 strands):** `Agriculture and Fishery Arts`, `Home Economics`, `Information and Communication Technology`, `Industrial Arts`
- **`BEEd` (Old Curriculum — 3 options):** `Early Childhood Education`, `Special Needs Education`, `No Specialization / Other`
- *(Automatically skipped for `BEEd` Current, `BECEd`, `BSNEd`, `BPEd`, `BCAEd`, `BTVTEd`, and any `Not Sure` path.)*

#### Step 2.4 — Selection Summary *(Edit / Confirm)*
- Displays selected **Degree** (acronym + full name), **Curriculum** (if asked), **Major / Specialization** (if applicable), **Assigned Examination Pathway**, and **Applicable Examination Components** (plus a **Flagged for Clarification** badge if `"Not Sure"` was chosen).
- **Buttons:** **`Edit`** (return to Step 2.1) | **`Confirm`** (runs `LetPathwayResolver` automatic assignment and advances to Stage 3).

---

### Stage 3 — Warm-Up Exercise Intro *(Step 3 of 4)*
- **Greeting:** `Hello, <Name>!`
- **Heading:** `How about a little warm-up exercise?`
- **Subtitle:** *"Answer 5 foundational PRC 2027 questions tailored for `<Selected Track / Major>` — with instant explanations after every item."*
- **Quick Overview Card:**
  - **5 PRC 2027-Relevant Items** — *"Real LET concepts — no fluff, ~2 minutes"*
  - **Instant PRC Rationales** — *"See why each answer is right immediately"*
- **Button:** **`Start Warm-Up Exercise`**

---

### Stage 4 — 5-Question PRC 2027 Warm-Up Exercise
A real, tailored 5-item diagnostic drill that immediately starts the user's learning stats and 1-day streak:
- **Elementary Track Mix:** 3 ProfEd + 2 GenEd questions
- **Secondary Track Mix:** 2 ProfEd + 2 GenEd + 1 Major question *(matching their chosen specialization)*

#### What the User Sees on Each Question
- **Header:** Subject pill (`PRC 2027 Warm-Up • <Subject>`) + `Question <1–5> of 5` + progress bar.
- **First-Question Hint** *(shown on Q1 before tapping)*: *"Tap an answer to see the PRC explanation right away."*
- **Question Card + 4 Choices (`A`, `B`, `C`, `D`):**
  - Tapping a choice locks the answer, highlights the **correct choice in green** (and any wrong pick in red), and reveals an **Instant PRC Rationale Card**:
    - Correct: **`Correct!`** + explanation
    - Incorrect: **`Correct Answer: <Letter>`** + explanation
- **Bottom Button** *(enabled once an answer is tapped)*:
  - Questions 1–4: **`Next Question`**
  - Question 5: **`See My Score`**

---

### Stage 5 — Warm-Up Score & Optional Share Story *(Step 4 of 4)*
- **Score Circle (`112×112`):** Shows percentage (e.g., `80%`) and fraction (`4 / 5`).
  - **75% or higher (Green theme):**
    - Heading: `Awesome start, <Name>!`
    - Subtitle: *"You already crossed the 75% PRC benchmark on your very first warm-up!"*
  - **Below 75% (Sunflower Yellow theme):**
    - Heading: `Great warm-up, <Name>!`
    - Subtitle: *"Every missed item is a step closer to passing the PRC LET 2027. You just started your 1-day streak!"*
- **Achievement Badge Pill:** `First Bloom Badge Unlocked • 1-Day Streak!`
- **User Choices:**
  1. **`Share to Story (Optional)`** *(Outlined button)* — Opens the **Share Story Studio** where they can pick from 3 card styles (*Dark Espresso*, *Sunflower*, *Paper*), copy a caption/link, or post directly to their Profile Activity feed.
  2. **`Continue to Bloom LPT`** *(Primary button — shows `"Opening Home..."` while finalizing)* — Completes onboarding, saves progress, syncs profile to Supabase, and enters the **Home Dashboard** with the **Interactive Tutorial** active.

---

## 4. Interactive Tutorial — 4-Step Feature Spotlight Tour

Immediately upon landing on the **Home Dashboard** for the first time, a dimmed spotlight overlay highlights 4 key areas of the app with a Sunflower Yellow focus ring and a floating guide card.

### How the User Controls the Tour
- **Advance:** Tap **`Next`** (or tap anywhere on the darkened backdrop).
- **Finish:** Tap **`Start Reviewing`** on Step 4.
- **Skip Anytime:** Tap **`Skip Guide`** in the top-right corner.
- *(Forward-only — there is no Back button, and once dismissed or finished, the tour does not appear again on future app launches.)*

### The 4 Spotlight Steps

| Step | Highlighted Area on Screen | Card Title | What the Tooltip Explains | Button |
| :--- | :--- | :--- | :--- | :--- |
| **1 / 4** | **Daily Study Goal & Live Stats Card** on Home | `Daily Study Goal & Live Stats` | *"Track your daily question target, accuracy, and PRC coverage at a glance. Tap the metrics strip anytime for detailed analytics."* | **`Next`** |
| **2 / 4** | **Smart "Up Next" Card** on Home | `Smart "Up Next" Study Guide` | *"Never wonder what to study next — Bloom LPT automatically recommends your highest-impact drill or reviewer."* | **`Next`** |
| **3 / 4** | **Center Raised Daisy Button** in the 5-tab bottom bar | `Bloom Community` | *"Tap the Daisy button anytime to share LPT mnemonics, notes, and study tips with fellow Future LPTs."* | **`Next`** |
| **4 / 4** | **Full 5-Tab Bottom Navigation Bar** (`Home`, `Learn`, `Bloom`, `Practice`, `Profile`) | `Learn, Practice & Profile` | *"Jump between 19 PRC reviewers, 435+ topic drills & timed mock exams, and your social study profile anytime."* | **`Start Reviewing`** |

---

## 5. Post-Tutorial — One-Time Study Reminders Prompt *(Android)*

Right after the user finishes or skips the 4-step Spotlight Tour (never during it), Android checks whether notification permission is already granted. If not, a one-time dialog appears:

- **Title:** `Allow Study Reminders?`
- **Message:** *"Allow Daisies&Drills to send gentle pop-up reminders for your daily LPT mini drills and streak alerts. You can turn them off anytime in Profile."*
- **Choices:**
  - **`Not Now`** — Closes the dialog without asking again.
  - **`Allow Notifications`** — Opens Android's system notification permission prompt; if allowed, automatically enables daily study reminders.

---

## 6. What Happens on Future App Opens

| Scenario | What the User Sees Next Time |
| :--- | :--- |
| **Closed mid-onboarding (Stages 0–3 or 5)** | Resumes automatically at their exact saved onboarding stage. |
| **Closed during the 5-question warm-up (Stage 4)** | Resumes cleanly at **Stage 3 (Warm-Up Intro)** so they can start the 5 items fresh. |
| **Closed during the Spotlight Tour** | Opens directly on the **Home Dashboard** (tour does not repeat); shows the one-time Study Reminders dialog if not yet answered. |
| **Normal return after completing onboarding** | Brief **Splash Screen** → straight into the **Home Dashboard** with their saved streak, daily goal, and SM-2 adaptive study plan ready to go. |
