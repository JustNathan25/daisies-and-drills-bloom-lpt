# Design System & Brand Identity

**App Name:** Daisies & Drills: Bloom LPT  
**Source of Truth:** Google Stitch — *Bloom LPT Review App* (`projects/4099168017125731210`)

---

## 1. Overview & Aesthetic

**Daisies & Drills: Bloom LPT** is a personal review companion for Licensure Examination for Teachers (LPT) candidates. The system blends modern educational clarity with the warmth of a friendly study notebook: crisp warm-white surfaces keep long reading and drill sessions comfortable, dark brown-black ink anchors every heading and question, and bright sunflower yellow highlights primary actions, progress, and active navigation.

- **Aesthetic:** *Modern Minimalism with Friendly Craft* — generous whitespace, smooth rounded cards, subtle warm elevation, and restrained floral-inspired accents (`local_florist` / daisy motif) that celebrate steady growth without visual clutter.
- **Target Viewport:** Mobile-first fluid layout (`390px` base viewport) with a 5-tab bottom navigation bar (`Home`, `Review`, `Quiz`, `Progress`, `Profile`).

---

## 2. Color Tokens

Inspired directly by the official **Daisies & Drills: Bloom LPT** emblem:

| Token | Hex | Usage |
| :--- | :--- | :--- |
| `primary` | `#FFC815` | Sunflower Yellow — primary CTAs, active nav indicators, progress bars, selected quiz options |
| `on-primary` | `#251A00` | Dark espresso text on sunflower yellow (high-contrast legibility) |
| `primary-container` | `#FFEFD0` | Soft warm yellow container (streak pills, icon tiles) |
| `on-primary-container` | `#3E2E00` | Text/icons inside `primary-container` |
| `secondary` | `#3A1D0C` | Logo Espresso — brand headers, key badges, high-emphasis icons |
| `on-secondary` | `#FFFFFF` | Text/icons on `secondary` |
| `secondary-container` | `#FFEDE6` | Warm blush-cream container |
| `on-secondary-container` | `#2F1405` | Text/icons inside `secondary-container` |
| `surface` | `#FEFCF7` | Warm paper-white page background |
| `surface-container-lowest` | `#FFFFFF` | Pure white elevated cards |
| `surface-container-low` | `#F9F7F2` | Subtle warm section surface |
| `surface-container` | `#F2F1EC` | Recessed containers / progress bar tracks |
| `surface-container-high` | `#E4E2DD` | Higher-contrast muted surface |
| `on-surface` | `#1B1C19` | Primary body/heading ink |
| `on-surface-variant` | `#474744` | Secondary text, subtitles, metadata |
| `outline` | `#777773` | Strong borders / dividers |
| `outline-variant` | `#E4E2DD` | Subtle `1px` warm card borders |
| `success` | `#2B5000` | Leaf green — mastery, passed benchmark, correct answers |
| `on-success` | `#FFFFFF` | Text/icons on `success` |
| `success-container` | `#D1FFA2` | Soft green feedback container |
| `on-success-container` | `#0E2000` | Text/icons inside `success-container` |
| `error` | `#BA1A1A` | Clear crimson — incorrect answers |
| `on-error` | `#FFFFFF` | Text/icons on `error` |
| `error-container` | `#FFDAD6` | Soft crimson feedback container |
| `on-error-container` | `#410002` | Text/icons inside `error-container` |

---

## 3. Typography

- **Display / Headings / Labels:** `Instrument Sans` — clean, friendly geometric warmth.
- **Body / Study Copy / Answer Choices:** `Alata` — crisp, open-counter legibility.
- **Metrics / Scores / Counters / Streaks:** `Source Code Pro` with `tabular-nums`.
- **Icons:** Material Symbols Outlined (`local_florist`, `menu_book`, `quiz`, `assignment`, `trending_up`, `history_edu`, `bookmark`, `bolt`, `verified`, `fact_check`, etc.).

| Token | Font Family | Size / Line Height | Weight | Letter Spacing |
| :--- | :--- | :--- | :--- | :--- |
| `display-lg` | Instrument Sans | `36px / 42px` | 700 | `-0.5px` |
| `display-lg-mobile` | Instrument Sans | `28px / 34px` | 700 | `-0.25px` |
| `headline-lg` | Instrument Sans | `24px / 30px` | 700 | `-0.25px` |
| `headline-md` | Instrument Sans | `20px / 26px` | 600 | `-0.15px` |
| `title-lg` | Instrument Sans | `17px / 22px` | 600 | `0px` |
| `title-md` | Instrument Sans | `15px / 20px` | 600 | `0px` |
| `body-lg` | Alata | `16px / 24px` | 400 | `0px` |
| `body-md` | Alata | `14px / 20px` | 400 | `0px` |
| `label-lg` | Instrument Sans | `14px / 18px` | 600 | `0.1px` |
| `label-md` | Instrument Sans | `12px / 16px` | 600 | `0.2px` |
| `label-sm` | Instrument Sans | `11px / 14px` | 500 | `0.2px` |
| `metric-lg` | Source Code Pro | `24px / 28px` | 700 | `-0.5px` |
| `metric-md` | Source Code Pro | `15px / 20px` | 600 | `0px` |

---

## 4. Layout, Elevation, Shapes & Motion

- **Spacing Grid (`4px` / `8px`):** `gutter-xs: 4px`, `gutter-sm: 8px`, `gutter-md: 12px`, `gutter-lg: 16px`, `gutter-xl: 24px`, `section: 32px`, `page-margin: 16px`.
- **Elevation:** Tonal contrast (`#FEFCF7` -> `#FFFFFF` cards) + `1px` warm borders (`#E4E2DD`) + ultra-soft warm ambient shadow (`0 2px 10px rgba(58, 29, 12, 0.04)`). No heavy drop shadows or frosted-glass blur.
- **Border Radius:** `sm: 8px`, `md / DEFAULT: 12px` (buttons, answer rows, inner icon containers), `lg: 16px` (cards), `xl: 20px` (feature cards), `full: 9999px` (pills/badges).
- **Motion:**
  - `state-change`: `120ms ease-out` (`transform` & `color` only).
  - `surface-enter`: `250ms cubic-bezier(0.2, 0, 0, 1)` (progress bars & card reveals).
  - No continuous looping or bouncing animations.

---

## 5. Voice & Content Strategy

- **Tone:** Encouraging, clear, student-focused — like a supportive study partner (*"Welcome back, future teacher!"*, *"Great Job, Future Teacher!"*, *"keep blooming one drill at a time"*).
- **Capitalization:** Sentence case for greetings, prompts, and descriptions; concise Title Case for navigation tabs and feature card titles (`Practice Quiz`, `Mock Examination`, `Study Materials`).
- **Action Labels:** Action-oriented verbs (`Start Daily 15-Item Drill`, `Resume Reviewer`, `Next Question`, `Retake Quiz`, `Review Quiz Result`, `Drill Weakest Topic`).
- **Numbers:** Always `tabular-nums` for percentages, scores, streaks, and counters (`Question 1 of 50`).

---

## 6. Designed Screens in Google Stitch

1. **Intro Splash Screen** (`390×884`) — Brand emblem, tagline, and loading indicator.
2. **Home Dashboard** (`390×1129`) — Streak badge, greeting & LPT exam countdown, Study Progress card, Daily Drill CTA, Study Hub grid, and Quick Review links.
3. **Study Materials Library** (`390×1180`) — Search bar, subject filter chips (`All`, `ProfEd`, `GenEd`, `Specialization`), Continue Reading card, and All Modules list.
4. **Practice Quiz** (`390×884`) — Question counter, bookmark toggle, Bloom Drill badge, 4 answer choices (`A`–`D`), navigation, and completion summary.
5. **Quiz & Exam Result** (`390×884`) — 75% LPT readiness benchmark banner, score & duration breakdown, 2-retake limit notice, retake/review actions, and locked Answer Review breakdown.
6. **My Progress** (`390×1069`) — Overall Readiness vs. 75% target, Drill Weakest Topic CTA, Subject Mastery bars (`ProfEd`, `GenEd`, `Specialization`), and Recent Sessions history.
