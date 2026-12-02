# Architecture & Tech Stack

**App Name:** Daisies & Drills: Bloom LPT  
**Status:** Planning — Aligned with Google Stitch Design (No code yet)

---

## 1. Tech Stack

| Layer | Candidate Options | Decision |
| :--- | :--- | :--- |
| **Frontend / Client** | Flutter (Android, iOS, Web) | **Flutter 3.50.1 / Dart 3.14.0** |
| **Styling / Tokens** | Flutter `ThemeData` + Stitch design tokens | **Flutter Material 3 Theme** |
| **Backend / Database** | Supabase (Postgres + Auth), Local-first (`shared_preferences`) | **Supabase (`Bloom-LPT`, `ap-southeast-1`) + Offline-First Sync** |
| **State Management** | Riverpod / Provider / Bloc | *TBD* |
| **Hosting / Deployment** | Google Play Store, App Store, Web (Vercel / Firebase Hosting) | *TBD* |

---

## 2. Core Data Entities (Mapped to Stitch Screens)

- **UserProfile:** Display name, target LPT exam date (for countdown), selected specialization, daily drill goal, current streak count, last active date.
- **StudyModule (Reviewer):** Title, subject (`ProfEd` | `GenEd` | `Specialization`), module number, summary, page count, estimated read minutes, content sections.
- **ReadingProgress:** Links `UserProfile` and `StudyModule`, percent read (`0–100`), status (`not_started` | `in_progress` | `completed`), saved/bookmarked flag, last opened timestamp.
- **Question:** Prompt, 4 choices (`A`–`D`), correct choice key, rationale/explanation, subject (`ProfEd` | `GenEd` | `Specialization`), topic/subtopic (e.g., `Assessment`), high-yield tag.
- **UserQuestionState:** Links `UserProfile` and `Question`, `isBookmarked`, `lastAnsweredCorrectly`, `incorrectCount` (powers *Review Incorrect Answers* and *Bookmarked Questions*).
- **QuizSession:** Mode (`daily_drill` | `practice_quiz` | `mock_exam` | `weakest_topic`), subject/topic filter, total items (e.g., 15, 30, 50, 150), score %, correct count, incorrect count, duration seconds, `retakesRemaining` (starts at `2`), `isReviewLocked` (boolean — set `true` once user opens Answer Review), completed timestamp.
- **SessionAnswer:** Links `QuizSession` and `Question`, selected choice, correctness.

---

## 3. Planned Source Directory Layout

*(To be scaffolded once tech stack is chosen)*

```text
src/
├── assets/              # Emblem, daisy illustrations, fonts
├── theme/               # Stitch color, typography, spacing, shape, motion tokens
├── components/          # Reusable UI primitives (Badge, Button, Card, BottomNav)
├── features/
│   ├── splash/          # Intro Splash Screen
│   ├── home/            # Home Dashboard, Streak, Study Hub, Quick Review
│   ├── materials/       # Study Materials Library & Module Reader
│   ├── quiz/            # Practice Quiz, Daily Drill, 150-Item Mock Exam
│   ├── results/         # Quiz & Exam Result, Retake Lock, Answer Review
│   ├── progress/        # My Progress, Subject Mastery, Recent Sessions
│   └── profile/         # Learner Profile & Exam Date Settings
├── data/                # Question banks, reviewer modules, repositories
├── state/               # Global/feature state stores
└── utils/               # Scoring (75% benchmark), timers, streak calculation
```
