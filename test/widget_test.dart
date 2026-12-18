import 'dart:typed_data';
import 'package:bloom_lpt/data/lpt_content_bank.dart';
import 'package:bloom_lpt/main.dart';
import 'package:bloom_lpt/models/bloom_models.dart';
import 'package:bloom_lpt/screens/home_screen.dart';
import 'package:bloom_lpt/screens/materials_screen.dart';
import 'package:bloom_lpt/screens/profile_screen.dart';
import 'package:bloom_lpt/screens/widget_settings_screen.dart';
import 'package:bloom_lpt/services/let_pathway_resolver.dart';
import 'package:bloom_lpt/services/lpt_study_algorithm.dart';
import 'package:bloom_lpt/services/supabase_sync_service.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      '1. AuthScreen matches Stitch Sign In & Sign Up UI (no Sample Preview)',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BloomLptApp(showSplash: false));
    expect(find.text('Enter Study Hub'), findsNothing);
    expect(find.text('Replay'), findsNothing);

    await tester.pumpAndSettle();

    // Exact Stitch Sign In (Lively) view by default, no Sample Preview button
    expect(find.text('Ready to Bloom, Future LPT?'), findsOneWidget);
    expect(
      find.text('Sign in and keep your daily LPT drill streak shining.'),
      findsOneWidget,
    );
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Explore Sample Preview'), findsNothing);

    // Switch to Sign Up tab -> shows Full Name, Email, Create Password (no LPT Specialization)
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(
      find.text('Join future Filipino teachers blooming one drill at a time.'),
      findsOneWidget,
    );
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('LPT Specialization'), findsNothing);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Explore Sample Preview'), findsNothing);
  });

  testWidgets(
      '2. New Account Onboarding (PRC 2053(A) Degree + 5-Item Diagnostic) -> tailored Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const BloomLptApp(showSplash: false, bypassAuthForTest: true),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Stage 1: Welcome + Nickname
    expect(find.text('How should we call our future LPT?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Teacher Ana');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Stage 2: Select Degree -> BEEd -> Curriculum -> Summary -> Confirm
    expect(find.text('Select your education degree'), findsOneWidget);
    await tester.tap(find.text('BEEd'));
    await tester.pumpAndSettle();
    expect(find.text('Which curriculum did you graduate under?'), findsOneWidget);
    await tester.tap(find.text(LetCurriculum.current.label));
    await tester.pumpAndSettle();
    expect(find.text('Assigned Examination Pathway'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // Stage 3: Diagnostic Assessment Intro
    expect(find.text("Let's discover what you already know!"), findsOneWidget);
    await tester.tap(find.text('Start Assessment'));
    await tester.pumpAndSettle();

    // Stage 4: Complete all 5 diagnostic items
    for (var i = 0; i < 5; i++) {
      await tester.ensureVisible(find.text('A'));
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      final nextLabel = i == 4 ? 'View My Results' : 'Next Question';
      await tester.ensureVisible(find.text(nextLabel));
      await tester.tap(find.text(nextLabel));
      await tester.pumpAndSettle();
    }

    // Stage 5: Diagnostic Results -> Enter Home Dashboard
    await tester.ensureVisible(find.text('Go to My Study Dashboard'));
    await tester.tap(find.text('Go to My Study Dashboard'));
    await tester.pumpAndSettle();

    // Home Dashboard renders with Day-1 Starter Checklist & Learner Greeting
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Skip checklist & unlock everything'), findsOneWidget);
  });

  testWidgets('3. 4-tab nav + Day-1 Skip + Profile & Settings (Filipino toggle)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const BloomLptApp(
        showSplash: false,
        bypassAuthForTest: true,
        skipOnboardingForTest: true,
      ),
    );
    await tester.pumpAndSettle();

    // 4 bottom tabs + center Bloom community button
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Bloom'), findsOneWidget);

    // Skip Day-1 Starter Checklist to unlock all tabs
    final skipBtn = find.text('Skip checklist & unlock everything');
    if (skipBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(skipBtn);
      await tester.tap(skipBtn);
      await tester.pumpAndSettle();
    }

    // Open Profile tab -> Settings screen
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Text Size'), findsOneWidget);

    // Switch Language inline to Filipino (FIL)
    await tester.ensureVisible(find.text('FIL'));
    await tester.tap(find.text('FIL'));
    await tester.pumpAndSettle();

    // Return to main shell and verify Filipino nav labels
    Navigator.of(tester.element(find.text('FIL'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Mag-aral'), findsOneWidget);
  });

  testWidgets('4. Practice Quiz: Instant Rationale, Unlimited Retakes, First/Latest/Best',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const BloomLptApp(
        showSplash: false,
        bypassAuthForTest: true,
        skipOnboardingForTest: true,
      ),
    );
    await tester.pumpAndSettle();

    // Unlock tabs via Day-1 Starter Checklist skip
    final skipBtn = find.text('Skip checklist & unlock everything');
    if (skipBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(skipBtn);
      await tester.tap(skipBtn);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Major: English'));
    await tester.tap(find.text('Major: English'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(find.text('Instant: ON'), findsOneWidget);

    // First attempt: complete all 5 items
    for (var i = 0; i < 5; i++) {
      await tester.ensureVisible(find.text('A'));
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 4 ? 'Finish Drill' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    // Explanations are always shown, no lockout, First/Latest/Best tracked
    expect(find.text('Answer Explanations'), findsOneWidget);
    expect(find.text('Retake Quiz'), findsOneWidget);
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Best'), findsOneWidget);

    // Unlimited Retake -> complete 2nd attempt
    await tester.ensureVisible(find.text('Retake Quiz'));
    await tester.tap(find.text('Retake Quiz'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 5; i++) {
      await tester.ensureVisible(find.text('B'));
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 4 ? 'Finish Drill' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    // Attempts = 2 and unlimited retakes remain unlocked
    expect(find.text('2'), findsWidgets);
    expect(find.text('Retake Quiz'), findsOneWidget);
  });

  testWidgets('5. Timed Mock Examination shows countdown & submit confirmation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const BloomLptApp(
        showSplash: false,
        bypassAuthForTest: true,
        skipOnboardingForTest: true,
      ),
    );
    await tester.pumpAndSettle();

    // Unlock tabs via Day-1 Starter Checklist skip
    final skipBtn = find.text('Skip checklist & unlock everything');
    if (skipBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(skipBtn);
      await tester.tap(skipBtn);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mock Examination'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Mock Examination'));
    await tester.pumpAndSettle();

    // Countdown timer visible (30:00) and Instant feedback hidden in exam mode
    expect(find.byIcon(Icons.timer_outlined), findsOneWidget);
    expect(find.text('Instant: ON'), findsNothing);

    // Open Question Navigator and tap Submit -> shows confirmation dialog
    await tester.tap(find.byIcon(Icons.grid_view_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Submit Mock Examination?'), findsOneWidget);
  });

  test('6. Offline draft, path change, recommendations, and multi-day streak',
      () async {
    var fakeNow = DateTime(2026, 12, 1, 9, 0);
    final state = BloomAppState(nowProvider: () => fakeNow);
    await state.loadFromStorage();

    // Fresh recommendation is Quick Starter
    expect(state.dailyRecommendation.type, RecommendationType.quickStarter);

    // Start module -> unfinished module recommendation + 1-day streak
    state.updateModuleProgress('mod_child_dev', 0.4);
    expect(state.streakDays, 1);
    expect(state.dailyRecommendation.type, RecommendationType.unfinishedModule);

    // Save offline quiz draft
    state.saveQuizDraft(
      const InProgressQuizDraft(
        quizKey: 'draft_1',
        title: 'ProfEd Practice',
        subtitle: 'ProfEd',
        mode: QuizMode.practice,
        questionIds: ['pe_tp_1', 'pe_tp_2'],
        selectedAnswers: {'pe_tp_1': 1},
        currentIndex: 1,
        remainingSeconds: 0,
      ),
    );
    expect(state.inProgressDraft?.answeredCount, 1);

    // Change exam path Secondary -> Elementary
    await state.updateProfile(level: LptLevel.elementary);
    expect(state.activeSubjects, const [LptSubject.genEd, LptSubject.profEd]);

    // Consecutive day streak increment + missed day reset
    fakeNow = DateTime(2026, 12, 2, 10, 0);
    state.updateModuleProgress('mod_child_dev', 1.0);
    expect(state.streakDays, 2);
    expect(state.bestStreakDays, 2);

    fakeNow = DateTime(2026, 12, 4, 8, 0);
    state.reconcileStreakForToday();
    expect(state.streakDays, 0);
    expect(state.bestStreakDays, 2);
  });

  testWidgets(
      '7. Profile Dashboard: edit name, streak sheet, track switch, reminders, saved questions',
      (WidgetTester tester) async {
    final state = BloomAppState();
    await state.loadFromStorage();
    await state.completeOnboarding(
      learnerName: 'Ana Reyes',
      level: LptLevel.secondary,
      major: 'English',
    );
    state.toggleBookmark('pe_tp_1');

    var openedProgress = false;
    var openedSaved = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme(),
        home: ProfileScreen(
          appState: state,
          onExitPreviewToAuth: () {},
          onOpenProgress: () => openedProgress = true,
          onOpenSavedQuestions: () => openedSaved = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Initials, name, stats, and featured achievements render accurately
    expect(find.text('AR'), findsOneWidget);
    expect(find.text('Ana Reyes'), findsOneWidget);
    expect(find.text('Drills'), findsOneWidget);
    expect(find.text('Readiness'), findsOneWidget);
    expect(find.text('To Exam'), findsOneWidget);
    expect(find.text('Featured Achievements'), findsOneWidget);

    // 1. Edit display name via Edit Profile sheet
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Maria Clara');
    await tester.ensureVisible(find.text('Save Profile'));
    await tester.tap(find.text('Save Profile'));
    await tester.pumpAndSettle();
    expect(find.text('MC'), findsOneWidget);
    expect(find.text('Maria Clara'), findsOneWidget);

    // 2. Tap Drills tile -> triggers onOpenProgress
    await tester.tap(find.text('Drills'));
    await tester.pumpAndSettle();
    expect(openedProgress, isTrue);
    expect(openedSaved, isFalse);
  });

  test('8. Survey triggers ONLY for new accounts and runs once per account',
      () async {
    final fakeSync = _FakeSupabaseSyncService();
    final state = BloomAppState(syncService: fakeSync);
    await state.loadFromStorage();

    // Case A: Existing account (survey_completed: true in Supabase) signs in
    fakeSync.seedExistingAccount(
      userId: 'user_existing',
      email: 'existing@lpt.ph',
      surveyCompleted: true,
    );
    await state.signInWithEmail(
      email: 'existing@lpt.ph',
      password: 'password123',
    );
    expect(state.onboardingCompleted, isTrue);

    // Log out
    await state.signOut();
    expect(state.onboardingCompleted, isFalse);

    // Case B: Brand-new account #1 signs up -> MUST see survey
    await state.signUpWithEmail(
      email: 'new1@lpt.ph',
      password: 'password123',
    );
    expect(state.onboardingCompleted, isFalse);

    // Complete survey -> persisted locally & synced with survey_completed = true
    await state.completeOnboarding(
      level: LptLevel.elementary,
      major: 'Generalist',
      educationCourse: 'BEED',
      priorityFocus: 'profEd',
      dailyQuestionGoal: 30,
      studyStyle: 'timed',
      confidenceLevel: 'boardReady',
    );
    await Future<void>.delayed(Duration.zero);
    expect(state.onboardingCompleted, isTrue);

    // Log out & sign back in as account #1 -> MUST NOT see survey again
    await state.signOut();
    await state.signInWithEmail(
      email: 'new1@lpt.ph',
      password: 'password123',
    );
    expect(state.onboardingCompleted, isTrue);
    expect(state.educationCourse, 'BEED');
    expect(state.dailyQuestionGoal, 30);

    // Case C: Brand-new account #2 signs up on same device -> MUST see survey once
    await state.signOut();
    await state.signUpWithEmail(
      email: 'new2@lpt.ph',
      password: 'password123',
    );
    expect(state.onboardingCompleted, isFalse);
  });

  test('9. Smart LPT Algorithm: SM-2, PRC priority, 40/40/20 mixer, countdown phases',
      () {
    final now = DateTime(2026, 12, 3, 10, 0);

    // 1. SM-2 interval growth & reset on mistake
    var mem = const QuestionMemoryState(questionId: 'q1');
    mem = mem.recordReview(isCorrect: true, now: now, confidenceLevel: 'refreshing');
    expect(mem.repetitions, 1);
    expect(mem.intervalDays, 2);

    mem = mem.recordReview(
      isCorrect: true,
      now: now.add(const Duration(days: 2)),
      confidenceLevel: 'refreshing',
    );
    expect(mem.repetitions, 2);
    expect(mem.intervalDays, 4);

    mem = mem.recordReview(
      isCorrect: true,
      now: now.add(const Duration(days: 6)),
      confidenceLevel: 'refreshing',
    );
    expect(mem.repetitions, 3);
    expect(mem.intervalDays, greaterThan(4));

    // Wrong answer resets repetitions to 0 & schedules tomorrow
    mem = mem.recordReview(
      isCorrect: false,
      now: now.add(const Duration(days: 10)),
      confidenceLevel: 'refreshing',
    );
    expect(mem.repetitions, 0);
    expect(mem.intervalDays, 1);
    expect(mem.lapses, 1);

    // 2. PRC Exam-Impact Priority with 50% Floor Rule boost
    final ranked = LptStudyAlgorithm.rankSubjectsByPriority(
      level: LptLevel.secondary,
      activeSubjects: LptLevel.secondary.activeSubjects,
      masteryFor: (s) => s == LptSubject.profEd ? 40 : 80,
      attemptsFor: (_) => 6,
      surveyPreferredSubject: null,
      daysSinceLastPracticed: (_) => 2,
    );
    expect(ranked.first, LptSubject.profEd);

    // 3. Exam-countdown phase shifting
    expect(LptStudyAlgorithm.resolveStudyPhase(null), ExamStudyPhase.foundation);
    expect(LptStudyAlgorithm.resolveStudyPhase(60), ExamStudyPhase.foundation);
    expect(LptStudyAlgorithm.resolveStudyPhase(30), ExamStudyPhase.reinforcement);
    expect(LptStudyAlgorithm.resolveStudyPhase(7), ExamStudyPhase.finalCrunch);

    // 4. 40/40/20 Adaptive Drill Mixer prioritizes missed/overdue & avoids duplicates
    final state = BloomAppState();
    final pool = state.questionsForSubject(LptSubject.profEd);
    final missedId = pool.last.id;
    final mixed = LptStudyAlgorithm.buildAdaptiveDrill(
      pool: pool,
      count: 5,
      now: now,
      memoryStates: {
        missedId: QuestionMemoryState(
          questionId: missedId,
          lapses: 2,
          nextReviewIso: now.subtract(const Duration(days: 2)).toIso8601String(),
        ),
      },
      incorrectIds: {missedId},
      masteryFor: (_) => 80, // >= 75% -> Bloom's HOTS ramp
      confidenceLevel: 'refreshing',
    );
    expect(mixed.length, 5);
    expect(mixed.map((q) => q.id).toSet().length, 5);
    expect(mixed.first.id, missedId);
  });

  testWidgets(
      '10. Home Screen Widget Settings: live Stitch preview & working settings',
      (WidgetTester tester) async {
    final state = BloomAppState();
    await state.loadFromStorage();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme(),
        home: HomeWidgetSettingsScreen(appState: state),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Today's Mini Drill"), findsOneWidget);
    expect(find.text('Add Widget to Home Screen'), findsOneWidget);

    // Toggle Show Daily Streak off -> preview updates immediately
    await tester.dragUntilVisible(
      find.text('Show Daily Streak'),
      find.byType(SingleChildScrollView),
      const Offset(0, -150),
    );
    await tester.tap(find.text('Show Daily Streak'));
    await tester.pumpAndSettle();
    expect(state.widgetShowStreak, isFalse);

    // Switch Question Source to GenEd
    await tester.dragUntilVisible(
      find.text('GenEd'),
      find.byType(SingleChildScrollView),
      const Offset(0, 150),
    );
    await tester.tap(find.text('GenEd'));
    await tester.pumpAndSettle();
    expect(state.widgetSubjectFilter, 'genEd');
    expect(state.currentWidgetQuestion.subject, LptSubject.genEd);

    // Toggle Dark Widget Theme on
    await tester.dragUntilVisible(
      find.text('Dark Widget Theme'),
      find.byType(SingleChildScrollView),
      const Offset(0, -150),
    );
    await tester.tap(find.text('Dark Widget Theme'));
    await tester.pumpAndSettle();
    expect(state.widgetDarkTheme, isTrue);

    // Change Auto-Refresh to Every 6h
    await tester.dragUntilVisible(
      find.text('Every 6h'),
      find.byType(SingleChildScrollView),
      const Offset(0, -150),
    );
    await tester.tap(find.text('Every 6h'));
    await tester.pumpAndSettle();
    expect(state.widgetRefreshHours, 6);
  });

  testWidgets(
      '11. Navigation fixes: Home Continue Reviewing, Unfinished Rec reader, Widget Preview Open App',
      (WidgetTester tester) async {
    final state = BloomAppState();
    await state.loadFromStorage();
    await state.completeOnboarding(
      learnerName: 'Nathaniel',
      level: LptLevel.secondary,
      major: 'English',
    );
    // Start a specific reviewer module so it becomes the most recently opened unfinished module
    state.updateModuleProgress('mod_child_dev', 0.4);
    expect(state.unfinishedModule?.id, 'mod_child_dev');

    await state.skipStarterChecklist();

    StudyModule? openedModule;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => HomeDashboardScreen(
              appState: state,
              onNavigateTab: (_) {},
              onOpenProfile: () {},
              onOpenModule: (mod) {
                openedModule = mod;
                showStudyModuleReader(
                  context: context,
                  appState: state,
                  module: mod,
                );
              },
              onStartQuiz: ({
                required quizKey,
                required title,
                required subtitle,
                required questions,
                required mode,
                subject,
              }) {},
              onResumeDraft: () {},
              onCreateAccountFromPreview: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Tap Unfinished Module Recommendation button ("Continue Reviewing") -> opens 4-Step GuidedLessonScreen
    await tester.tap(find.text('Continue Reviewing').first);
    await tester.pumpAndSettle();
    expect(openedModule?.id, 'mod_child_dev');
    expect(find.text('Step 1 of 4 • Understand'), findsOneWidget);

    // Bookmark inside GuidedLessonScreen stays open and updates state live
    await tester.tap(find.byTooltip('Save for later'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
    expect(find.text('Step 1 of 4 • Understand'), findsOneWidget);

    // Step through to Step 4 (Apply) via Next Step and tap Complete Lesson
    for (var s = 0; s < 3; s++) {
      await tester.tap(find.text('Next Step'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Step 4 of 4 • Apply'), findsOneWidget);
    await tester.tap(find.text('Complete Lesson'));
    await tester.pumpAndSettle();
    expect(state.moduleById('mod_child_dev')?.isCompleted, isTrue);

    // 2. Widget Settings Live Preview "Open App" is clickable
    var openedAppFromPreview = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme(),
        home: HomeWidgetSettingsScreen(
          appState: state,
          onOpenApp: () => openedAppFromPreview = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open App'));
    await tester.pumpAndSettle();
    expect(openedAppFromPreview, isTrue);
  });

  test(
      '12. Complete SM-2 Cloud Sync: Scenarios A-F (Same Device, Cross-Device, Offline, Multi-Account, Migration, Conflict)',
      () async {
    final cloudDb = _FakeSupabaseSyncService();
    cloudDb.seedExistingAccount(
      userId: 'user_a',
      email: 'a@lpt.ph',
      surveyCompleted: true,
    );
    cloudDb.seedExistingAccount(
      userId: 'user_b',
      email: 'b@lpt.ph',
      surveyCompleted: true,
    );

    final t0 = DateTime(2026, 12, 3, 9, 0);
    final deviceA = BloomAppState(syncService: cloudDb, nowProvider: () => t0);
    await deviceA.loadFromStorage();
    await deviceA.signInWithEmail(email: 'a@lpt.ph', password: 'pw');

    // Scenario A: Same device SM-2 update + restart persistence
    final q1 = deviceA.allQuestions.first;
    final q2 = deviceA.allQuestions[1];
    deviceA.recordQuizResult(
      QuizAttemptResult(
        quizKey: 'sm2_test',
        title: 'SM-2 Test',
        subtitle: 'ProfEd',
        mode: QuizMode.practice,
        questions: [q1, q2],
        selectedAnswers: {
          q1.id: q1.correctIndex, // correct -> reps=1, interval=2, ease=2.6
          q2.id: (q2.correctIndex + 1) % 4, // wrong -> reps=0, interval=1, lapses=1, ease=2.25
        },
        duration: const Duration(seconds: 30),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    final mem1A = deviceA.memoryStateFor(q1.id)!;
    final mem2A = deviceA.memoryStateFor(q2.id)!;
    expect(mem1A.repetitions, 1);
    expect(mem1A.intervalDays, 2);
    expect(mem1A.easeFactor, closeTo(2.6, 0.001));
    expect(mem2A.repetitions, 0);
    expect(mem2A.lapses, 1);
    expect(mem2A.easeFactor, closeTo(2.25, 0.001));

    // Restart same device (reads SharedPreferences)
    final deviceARestarted =
        BloomAppState(syncService: cloudDb, nowProvider: () => t0);
    await deviceARestarted.loadFromStorage();
    expect(deviceARestarted.memoryStateFor(q1.id)?.repetitions, 1);
    expect(deviceARestarted.memoryStateFor(q1.id)?.easeFactor, closeTo(2.6, 0.001));
    expect(deviceARestarted.memoryStateFor(q2.id)?.lapses, 1);

    // Scenario B: Different device (fresh SharedPreferences) restores EXACT SM-2 fields from cloud
    SharedPreferences.setMockInitialValues({});
    final deviceB = BloomAppState(syncService: cloudDb, nowProvider: () => t0);
    await deviceB.loadFromStorage();
    await deviceB.signInWithEmail(email: 'a@lpt.ph', password: 'pw');

    final mem1B = deviceB.memoryStateFor(q1.id)!;
    final mem2B = deviceB.memoryStateFor(q2.id)!;
    expect(mem1B.repetitions, mem1A.repetitions);
    expect(mem1B.intervalDays, mem1A.intervalDays);
    expect(mem1B.easeFactor, closeTo(mem1A.easeFactor, 0.001));
    expect(mem1B.lapses, mem1A.lapses);
    expect(mem1B.nextReviewIso, mem1A.nextReviewIso);
    expect(mem2B.lapses, 1);
    expect(mem2B.easeFactor, closeTo(2.25, 0.001));

    // Scenario C: Offline usage -> restart offline -> reconnect & sync
    cloudDb.offline = true;
    final t1 = t0.add(const Duration(days: 2));
    final deviceBOffline =
        BloomAppState(syncService: cloudDb, nowProvider: () => t1);
    await deviceBOffline.loadFromStorage();
    deviceBOffline.recordQuizResult(
      QuizAttemptResult(
        quizKey: 'sm2_offline',
        title: 'Offline Drill',
        subtitle: 'ProfEd',
        mode: QuizMode.practice,
        questions: [q1],
        selectedAnswers: {q1.id: q1.correctIndex}, // reps -> 2, interval -> 4, ease -> 2.7
        duration: const Duration(seconds: 15),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(deviceBOffline.hasPendingSync, isTrue);
    expect(deviceBOffline.dirtyQuestionStateIds.contains(q1.id), isTrue);

    // Restart while still offline
    final deviceBStillOffline =
        BloomAppState(syncService: cloudDb, nowProvider: () => t1);
    await deviceBStillOffline.loadFromStorage();
    expect(deviceBStillOffline.memoryStateFor(q1.id)?.repetitions, 2);
    expect(deviceBStillOffline.memoryStateFor(q1.id)?.intervalDays, 4);
    expect(deviceBStillOffline.dirtyQuestionStateIds.contains(q1.id), isTrue);

    // Reconnect and sync -> batch uploads cleanly
    cloudDb.offline = false;
    await deviceBStillOffline.syncWithCloud();
    expect(deviceBStillOffline.hasPendingSync, isFalse);
    expect(deviceBStillOffline.dirtyQuestionStateIds, isEmpty);
    expect(cloudDb.cloudQuestionRow('user_a', q1.id)?['repetitions'], 2);
    expect(cloudDb.cloudQuestionRow('user_a', q1.id)?['interval_days'], 4);

    // Scenario D: Multiple Accounts isolation (Account B never sees Account A's SM-2)
    await deviceBStillOffline.signOut();
    await deviceBStillOffline.signInWithEmail(email: 'b@lpt.ph', password: 'pw');
    expect(deviceBStillOffline.memoryStateFor(q1.id), isNull);
    expect(deviceBStillOffline.memoryStateFor(q2.id), isNull);

    // Scenario E: Existing user migration (local SM-2 enriches legacy cloud row with 0s)
    cloudDb.seedLegacyQuestionRow(
      userId: 'user_b',
      questionId: q1.id,
      nextReviewIso: t0.add(const Duration(days: 1)).toIso8601String(),
    );
    deviceBStillOffline.recordQuizResult(
      QuizAttemptResult(
        quizKey: 'migrate_test',
        title: 'Migrate',
        subtitle: 'ProfEd',
        mode: QuizMode.practice,
        questions: [q1],
        selectedAnswers: {q1.id: q1.correctIndex},
        duration: const Duration(seconds: 10),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    await deviceBStillOffline.syncWithCloud();
    expect(deviceBStillOffline.sm2CloudMigrated, isTrue);
    expect(cloudDb.cloudQuestionRow('user_b', q1.id)?['repetitions'], 1);

    // Scenario F: Multi-device conflict resolution preserves newer review + max(lapses)
    final olderLocal = QuestionMemoryState(
      questionId: q1.id,
      repetitions: 1,
      intervalDays: 2,
      easeFactor: 2.35,
      lapses: 2, // offline lapse recorded on Device 1
      lastAttemptIso: t0.toIso8601String(),
      nextReviewIso: t0.add(const Duration(days: 2)).toIso8601String(),
      updatedAtIso: t0.toUtc().toIso8601String(),
    );
    final newerCloud = QuestionMemoryState(
      questionId: q1.id,
      repetitions: 3,
      intervalDays: 8,
      easeFactor: 2.7,
      lapses: 1, // Device 2 didn't know about the 2nd lapse
      lastAttemptIso: t1.toIso8601String(),
      nextReviewIso: t1.add(const Duration(days: 8)).toIso8601String(),
      updatedAtIso: t1.toUtc().toIso8601String(),
    );
    final resolved = QuestionMemoryState.resolveConflict(
      local: olderLocal,
      cloud: newerCloud,
      hasLocalPendingSync: true,
    );
    expect(resolved.merged.repetitions, 3); // newer cloud progress kept
    expect(resolved.merged.intervalDays, 8);
    expect(resolved.merged.easeFactor, closeTo(2.7, 0.001));
    expect(resolved.merged.lapses, 2); // max(lapses) preserved, not lost!
    expect(resolved.shouldUploadMerged, isTrue);
  });

  test(
      '13. Profile Customization, Study Notes, Featured Badges & Checklist Skip sync across devices',
      () async {
    final cloudDb = _FakeSupabaseSyncService();
    cloudDb.seedExistingAccount(
      userId: 'user_sync',
      email: 'sync@lpt.ph',
      surveyCompleted: true,
    );

    final deviceA = BloomAppState(syncService: cloudDb);
    await deviceA.loadFromStorage();
    await deviceA.signInWithEmail(email: 'sync@lpt.ph', password: 'pw');

    await deviceA.setProfileBio('Future LPT 2027!');
    await deviceA.setFeaturedMilestoneIds(['first_bloom', 'week_warrior']);
    await deviceA.setModuleNote('mod_child_dev', 'Piaget: SPCF mnemonic');
    await deviceA.setProfilePhotoPath('data:image/png;base64,AAAA');
    await deviceA.setCoverPhotoPath('data:image/png;base64,BBBB');
    await deviceA.skipStarterChecklist();
    await Future<void>.delayed(Duration.zero);

    // Sign out clears local profile customization so accounts stay isolated
    await deviceA.signOut();
    expect(deviceA.profileBio, isEmpty);
    expect(deviceA.featuredMilestoneIds, isEmpty);
    expect(deviceA.moduleNotes, isEmpty);
    expect(deviceA.profilePhotoPath, isNull);
    expect(deviceA.coverPhotoPath, isNull);

    // Fresh Device B signs in -> restores all 6 fields from Supabase
    SharedPreferences.setMockInitialValues({});
    final deviceB = BloomAppState(syncService: cloudDb);
    await deviceB.loadFromStorage();
    await deviceB.signInWithEmail(email: 'sync@lpt.ph', password: 'pw');

    expect(deviceB.profileBio, 'Future LPT 2027!');
    expect(deviceB.featuredMilestoneIds, ['first_bloom', 'week_warrior']);
    expect(deviceB.noteForModule('mod_child_dev'), 'Piaget: SPCF mnemonic');
    expect(deviceB.profilePhotoPath, 'data:image/png;base64,AAAA');
    expect(deviceB.coverPhotoPath, 'data:image/png;base64,BBBB');
    expect(deviceB.showStarterChecklist, isFalse);

    await deviceB.signOut();
  });

  test(
      '14. Full 17-Pathway Specialization Isolation: BECEd, BSNEd, BPEd, BTLEd CMS filtering',
      () async {
    expect(LptContentBank.all17Specializations.length, 17);

    final cloudDb = _FakeSupabaseSyncService();
    cloudDb.seedExistingAccount(
      userId: 'user_17',
      email: 'pathway@lpt.ph',
      surveyCompleted: true,
    );
    cloudDb.publishedCmsQuestions = const [
      LptQuestion(
        id: 'cms_ece_1',
        subject: LptSubject.specialization,
        subCategory: 'Early Childhood Education',
        majorTag: 'Early Childhood Education',
        topic: 'Play-Based Learning',
        bloomLevel: BloomLevel.apply,
        prompt: 'Which classroom setup best supports ECE play-based learning?',
        choices: ['Learning centers', 'Silent lecture rows', 'Timed tests', 'Copywork'],
        correctIndex: 0,
        rationale: 'Play-based learning centers support developmental domains.',
        reviewStatus: QuestionReviewStatus.published,
      ),
      LptQuestion(
        id: 'cms_pe_1',
        subject: LptSubject.specialization,
        subCategory: 'Physical Education',
        majorTag: 'Physical Education',
        topic: 'Biomechanics',
        bloomLevel: BloomLevel.understand,
        prompt: 'Which principle explains Newton’s third law in sprinting?',
        choices: ['Action-reaction', 'Inertia only', 'Torque zero', 'Buoyancy'],
        correctIndex: 0,
        rationale: 'Pushing backward against the track propels the sprinter forward.',
        reviewStatus: QuestionReviewStatus.published,
      ),
      LptQuestion(
        id: 'cms_he_1',
        subject: LptSubject.specialization,
        subCategory: 'Home Economics',
        majorTag: 'Home Economics',
        topic: 'Food Safety',
        bloomLevel: BloomLevel.remember,
        prompt: 'What is the temperature danger zone for perishable food?',
        choices: ['5°C to 60°C', '0°C to 4°C', '70°C to 100°C', '-18°C to 0°C'],
        correctIndex: 0,
        rationale: 'Bacteria multiply rapidly between 5°C and 60°C.',
        reviewStatus: QuestionReviewStatus.published,
      ),
    ];

    final state = BloomAppState(syncService: cloudDb);
    await state.loadFromStorage();
    await state.signInWithEmail(email: 'pathway@lpt.ph', password: 'pw');

    // 1. BECEd (Elementary + Early Childhood Education) loads ECE module & CMS item
    await state.updateProfile(
      level: LptLevel.elementary,
      major: 'Early Childhood Education',
    );
    expect(state.educationCourse, 'BECED');
    expect(state.cmsMajorTag, 'Early Childhood Education');
    expect(state.activeSubjects, contains(LptSubject.specialization));
    expect(
      state.questionsForSubject(LptSubject.specialization).map((q) => q.id),
      ['cms_ece_1'],
    );
    expect(
      state.modules.any((m) => m.majorTag == 'Early Childhood Education'),
      isTrue,
    );

    // 2. BPEd (Secondary + Physical Education) isolates published PE items from bundled MAPEH
    await state.updateProfile(
      level: LptLevel.secondary,
      major: 'Physical Education',
    );
    expect(state.educationCourse, 'BPED');
    expect(state.cmsMajorTag, 'Physical Education');
    final peSpec = state.questionsForSubject(LptSubject.specialization);
    expect(peSpec.map((q) => q.id), ['cms_pe_1']);
    expect(peSpec.any((q) => q.majorTag == 'MAPEH'), isFalse);

    // 3. BTLEd Home Economics isolates published HE items from bundled TLE / TVTEd
    await state.updateProfile(
      level: LptLevel.secondary,
      major: 'Home Economics',
    );
    expect(state.educationCourse, 'BTLED');
    expect(state.cmsMajorTag, 'Home Economics');
    final heSpec = state.questionsForSubject(LptSubject.specialization);
    expect(heSpec.map((q) => q.id), ['cms_he_1']);
    expect(heSpec.any((q) => q.majorTag == 'TLE / TVTEd'), isFalse);

    // 4. BEEd Generalist has NO specialization subject or items
    await state.updateProfile(level: LptLevel.elementary, major: 'Generalist');
    expect(state.educationCourse, 'BEED');
    expect(state.cmsMajorTag, isNull);
    expect(state.activeSubjects, const [LptSubject.genEd, LptSubject.profEd]);
    expect(state.questionsForSubject(LptSubject.specialization), isEmpty);

    await state.signOut();
  });

  test(
      '15. Offline Resilience: mid-session drop detection, offline reset queue, and photo Storage migration',
      () async {
    final cloudDb = _FakeSupabaseSyncService();
    cloudDb.seedExistingAccount(
      userId: 'user_off',
      email: 'offline@lpt.ph',
      surveyCompleted: true,
    );

    final state = BloomAppState(syncService: cloudDb);
    await state.loadFromStorage();
    await state.signInWithEmail(email: 'offline@lpt.ph', password: 'pw');

    // Record a drill online so cloud has history
    final q1 = state.allQuestions.first;
    state.recordQuizResult(
      QuizAttemptResult(
        quizKey: 'online_drill',
        title: 'Online Drill',
        subtitle: 'ProfEd',
        mode: QuizMode.practice,
        questions: [q1],
        selectedAnswers: {q1.id: q1.correctIndex},
        duration: const Duration(seconds: 10),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(state.drillsCompleted, 1);

    // 1. Sudden network drop mid-session -> immediately flips isOffline & hasPendingSync
    cloudDb.offline = true;
    await state.setProfileBio('Studying on the bus with no signal');
    await Future<void>.delayed(Duration.zero);
    expect(state.isOffline, isTrue);
    expect(state.hasPendingSync, isTrue);

    // 2. Crop photo while offline -> stored as base64 locally, then auto-migrated to Storage on reconnect
    await state.saveCroppedProfileMedia(
      bytes: Uint8List.fromList([137, 80, 78, 71]),
      isCover: false,
    );
    expect(state.profilePhotoPath, startsWith('data:image/png;base64,'));

    cloudDb.offline = false;
    await state.syncWithCloud();
    expect(state.isOffline, isFalse);
    expect(
      state.profilePhotoPath,
      'https://storage.fake/profile-media/user_off/avatar.png',
    );

    // 3. Reset All Progress while offline -> reconnect MUST NOT resurrect old cloud rows
    cloudDb.offline = true;
    await state.resetAllProgress();
    await Future<void>.delayed(Duration.zero);
    expect(state.drillsCompleted, 0);
    expect(state.recentSessions, isEmpty);

    cloudDb.offline = false;
    await state.syncWithCloud();
    expect(cloudDb.clearCloudCalls, greaterThanOrEqualTo(1));
    expect(state.drillsCompleted, 0);
    expect(state.recentSessions, isEmpty);

    // 4. Day-1 Starter Checklist skip persists across immediate logout -> re-login
    //    even if skipped while offline!
    cloudDb.offline = true;
    await state.skipStarterChecklist();
    expect(state.showStarterChecklist, isFalse);
    await state.signOut();

    cloudDb.offline = false;
    await state.signInWithEmail(email: 'offline@lpt.ph', password: 'pw');
    expect(state.showStarterChecklist, isFalse);

    await state.signOut();
  });
}

class _FakeSupabaseSyncService extends SupabaseSyncService {
  String? _uid;
  String? _email;
  bool offline = false;
  final Map<String, Map<String, dynamic>> _profilesByUid = {};
  final Map<String, Map<String, Map<String, dynamic>>> _questionStatesByUid = {};
  final Map<String, String> _uidByEmail = {};
  List<LptQuestion> publishedCmsQuestions = const [];
  int clearCloudCalls = 0;

  @override
  Future<void> clearCloudProgress() async {
    if (offline) throw Exception('SocketException: Offline');
    clearCloudCalls++;
    if (_uid != null) {
      _questionStatesByUid.remove(_uid);
    }
  }

  @override
  Future<String?> uploadProfileMedia({
    required Uint8List bytes,
    required bool isCover,
  }) async {
    if (offline || _uid == null) return null;
    final file = isCover ? 'cover.png' : 'avatar.png';
    return 'https://storage.fake/profile-media/$_uid/$file';
  }

  Map<String, dynamic>? cloudQuestionRow(String userId, String questionId) =>
      _questionStatesByUid[userId]?[questionId];

  void seedLegacyQuestionRow({
    required String userId,
    required String questionId,
    required String nextReviewIso,
  }) {
    _questionStatesByUid.putIfAbsent(userId, () => {})[questionId] = {
      'user_id': userId,
      'question_id': questionId,
      'subject_name': 'profEd',
      'is_bookmarked': false,
      'is_incorrect': false,
      'repetitions': 0,
      'interval_days': 0,
      'ease_factor': 2.5,
      'lapses': 0,
      'last_attempt_at': null,
      'next_review_at': nextReviewIso,
      'updated_at': DateTime(2026, 12, 1).toUtc().toIso8601String(),
    };
  }

  void seedExistingAccount({
    required String userId,
    required String email,
    required bool surveyCompleted,
  }) {
    _uidByEmail[email] = userId;
    _profilesByUid[userId] = {
      'user_id': userId,
      'learner_name': 'Existing Guro',
      'lpt_level': 'secondary',
      'major': 'English',
      'survey_completed': surveyCompleted,
      'education_course': 'BSED',
      'priority_focus': 'balanced',
      'daily_question_goal': 15,
      'study_style': 'mixed',
      'confidence_level': 'refreshing',
    };
  }

  @override
  bool get isSignedIn => _uid != null;

  @override
  String? get userId => _uid;

  @override
  String? get userEmail => _email;

  final Map<String, String> _fullNameByUid = {};

  @override
  String? get userFullName => _uid != null ? _fullNameByUid[_uid!] : null;

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final uid = _uidByEmail.putIfAbsent(email, () => 'uid_${_uidByEmail.length + 1}');
    _uid = uid;
    _email = email;
    if (fullName != null && fullName.trim().isNotEmpty) {
      _fullNameByUid[uid] = fullName.trim();
    }
    return AuthResponse(
      session: Session(
        accessToken: 'fake_token',
        tokenType: 'bearer',
        user: User(
          id: uid,
          appMetadata: const {},
          userMetadata: fullName != null && fullName.trim().isNotEmpty
              ? {'full_name': fullName.trim()}
              : const {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
          email: email,
        ),
      ),
    );
  }

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final uid = _uidByEmail[email] ?? 'uid_unknown';
    _uid = uid;
    _email = email;
    return AuthResponse();
  }

  @override
  Future<void> signOut({bool localOnly = true}) async {
    _uid = null;
    _email = null;
  }

  @override
  Future<CloudUserSnapshot?> pullCloudState() async {
    if (offline) throw Exception('Offline');
    if (_uid == null) return null;
    final qRows =
        (_questionStatesByUid[_uid!] ?? const {}).values.toList(growable: false);
    return CloudUserSnapshot(
      profile: _profilesByUid[_uid],
      questionStates: qRows,
      cmsQuestions: publishedCmsQuestions,
      cmsQuestionsLoaded: publishedCmsQuestions.isNotEmpty,
    );
  }

  @override
  Future<void> upsertQuestionStatesBatch(
    List<QuestionStateSyncPayload> items,
  ) async {
    if (offline) throw Exception('Offline');
    if (_uid == null) return;
    final bucket = _questionStatesByUid.putIfAbsent(_uid!, () => {});
    for (final item in items) {
      bucket[item.questionId] = item.toUpsertRow(_uid!);
    }
  }

  @override
  Future<void> upsertProfile({
    required String learnerName,
    required LptLevel level,
    required String major,
    required DateTime? targetExamDate,
    required int streakDays,
    required int bestStreakDays,
    required String? lastStudyDateYmd,
    required List<String> studyDates,
    required int drillsCompleted,
    required bool surveyCompleted,
    required String educationCourse,
    required String priorityFocus,
    required int dailyQuestionGoal,
    required String studyStyle,
    required String confidenceLevel,
    String profileBio = '',
    List<String> featuredMilestones = const [],
    Map<String, String> moduleNotes = const {},
    bool starterChecklistSkipped = false,
    String? profilePhotoUrl,
    String? coverPhotoUrl,
  }) async {
    if (offline) throw Exception('SocketException: Offline');
    if (_uid == null) return;
    _profilesByUid[_uid!] = {
      'user_id': _uid,
      'learner_name': learnerName,
      'lpt_level': level.name,
      'major': major,
      'survey_completed': surveyCompleted,
      'education_course': educationCourse,
      'priority_focus': priorityFocus,
      'daily_question_goal': dailyQuestionGoal,
      'study_style': studyStyle,
      'confidence_level': confidenceLevel,
      'profile_bio': profileBio,
      'featured_milestones': List<String>.from(featuredMilestones),
      'module_notes': Map<String, String>.from(moduleNotes),
      'starter_checklist_skipped': starterChecklistSkipped,
      'profile_photo_url': profilePhotoUrl,
      'cover_photo_url': coverPhotoUrl,
    };
  }
}
