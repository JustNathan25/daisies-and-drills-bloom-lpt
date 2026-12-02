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
