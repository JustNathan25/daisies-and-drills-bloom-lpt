# Product Requirements Document (PRD)

**App Name:** Daisies & Drills: Bloom LPT  
**Design Reference:** Google Stitch — *Bloom LPT Review App*  
**Status:** Aligned with Stitch Design (Pre-Coding)  
**Last Updated:** 2026-12-02

---

## 1. Vision & Purpose

**Daisies & Drills: Bloom LPT** is a mobile-first review companion for Licensure Examination for Teachers (LPT) candidates. It pairs structured study reviewers, topic drills, and timed mock examinations with encouraging daily streak tracking and subject mastery insights to help future teachers surpass the **75% LPT passing benchmark**.

---

## 2. Target Audience

- **Primary:** Aspiring Licensed Professional Teachers (LPTs) preparing for the LET across **Professional Education (ProfEd)**, **General Education (GenEd)**, and **Area of Specialization**.
- **Secondary:** Education students building daily study habits through short, structured drills.

---

## 3. Navigation Architecture

Bottom navigation bar with 5 primary tabs:
1. **Home** — Dashboard, daily drill CTA, study hub, and quick review shortcuts.
2. **Review** — Study Materials Library (structured LPT reviewers & reading progress).
3. **Quiz** — Practice Quizzes & Timed Mock Examinations.
4. **Progress** — Overall readiness, subject mastery breakdown, and recent session history.
5. **Profile** — Learner profile, exam track/specialization, target LPT exam date, and preferences *(to be designed)*.

---

## 4. Core Features (Derived from Stitch Design)

### 4.1 Intro Splash Screen
- [ ] Brand emblem (`Daisies & Drills: Bloom LPT`), encouraging tagline (*"Grow your confidence and master every LPT drill, one question at a time."*), and initialization indicator.

### 4.2 Home Dashboard
- [ ] Top brand header with active **study streak pill** (e.g., `6-day streak`).
- [ ] Personalized greeting and **LPT exam countdown** (e.g., *"18 days until your LPT exam — keep blooming one drill at a time."*).
- [ ] **Study Progress Card:** Overall ProfEd & GenEd readiness percentage, drills completed (`370 / 500`), average mock score, and primary CTA (**Start Daily 15-Item Drill**).
- [ ] **Study Hub (2×2 Grid):**
  - **Study Materials** (structured review notes count)
  - **Practice Quiz** (topic drills)
  - **Mock Examination** (timed 150-item exam)
  - **My Progress** (subject mastery)
- [ ] **Quick Review:**
  - **Review Incorrect Answers** (with count badge of missed items)
  - **Bookmarked Questions** (with count badge of saved high-yield items)

### 4.3 Study Materials Library (`Review` Tab)
- [ ] Search bar and subject category filter chips: `All`, `ProfEd`, `GenEd`, `Specialization`.
- [ ] **Continue Reading Card:** Highlights the active module with completion percentage, estimated time left, topic summary, and **Resume Reviewer** CTA.
- [ ] **All Modules List:** Reviewer cards showing subject tag, page count, reading time or completion status (`Completed`, `% read`, `Saved`).

### 4.4 Practice Quiz & Mock Examination (`Quiz` Tab)
- [ ] Header with subject/topic breadcrumb, back action, and **Bookmark** toggle per question.
- [ ] Question progress indicator (`Question 1 of 50`) and `Bloom Drill` badge.
- [ ] Multiple-choice options (`A`, `B`, `C`, `D`) with clear selection state and **Next Question** progression.
- [ ] Timed **150-item Mock Examination** mode simulating the full LPT experience.

### 4.5 Quiz & Exam Result + Retake Policy
- [ ] Pass/fail readiness banner benchmarked against the **75% LPT passing score** (*"Great Job, Future Teacher! You passed the 75% LPT readiness benchmark."*).
- [ ] Score card with final percentage, item ratio (`42 / 50 Items`), duration (`18m 40s`), and Correct / Incorrect counts.
- [ ] **Retake & Review Lock Rule:**
  - Up to **2 retakes allowed** per quiz/exam session (`Retake Quiz (2 left)`).
  - Selecting **Review Quiz Result** unlocks the detailed **Answer Review** (showing learner's answer vs. correct answer per item) and **locks further retakes** for that attempt.
- [ ] Action buttons: `Retake Quiz`, `Review Quiz Result`, and `Go to Dashboard`.

### 4.6 My Progress (`Progress` Tab)
- [ ] **Overall Readiness Card:** Current readiness % vs. `Target passing score: 75%`, drills completed, average mock score, and **Drill Weakest Topic** CTA.
- [ ] **Subject Mastery Breakdown:** Progress bars for:
  - Professional Education (`ProfEd`)
  - General Education (`GenEd`)
  - Specialization
- [ ] **Recent Sessions History:** List of recent timed drills, mixed reviews, and full mock exams with date, item count, and score %.

---

## 5. Open Decisions Before Coding

1. **Target Platform / Framework:** Web/PWA (React / Next.js), Flutter, or React Native (Expo)?
2. **Backend & Storage:** Supabase (Auth + Postgres for cloud sync) or local-first storage for MVP?
3. **Profile Screen:** Confirm what settings/preferences belong in the `Profile` tab (exam date, specialization, daily drill goal, notifications).
4. **Question & Reviewer Content:** Format for importing/managing LPT question banks and study module notes (JSON/Markdown or database-backed).
