import 'package:bloom_lpt/main.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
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

  testWidgets('0. Unauthenticated user hits required AuthScreen (no Guest Mode)',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BloomLptApp(showSplash: true));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Enter Study Hub'));
    await tester.pumpAndSettle();

    expect(find.text('Create your LPT account'), findsOneWidget);
    expect(find.text('Create Account'), findsWidgets);
    expect(find.textContaining('Guest'), findsNothing);

    // Toggle to Sign In tab
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back, future LPT!'), findsOneWidget);
  });

  testWidgets('1. Authenticated fresh user completes Onboarding -> Zero-State Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const BloomLptApp(showSplash: false, bypassAuthForTest: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Set up your LPT review plan'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Maria');
    await tester.tap(find.text('Elementary (BEEd)'));
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('Start My LPT Journey'),
      find.byType(SingleChildScrollView),
      const Offset(0, -250),
    );
    await tester.tap(find.text('Start My LPT Journey'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Maria!'), findsOneWidget);
    expect(find.text('0-day streak'), findsWidgets);
    expect(find.text('0 / 150'), findsOneWidget);
    expect(find.text('Start First Daily Drill'), findsOneWidget);
  });

  testWidgets('2. All 5 bottom tabs start cleanly with zero pre-filled data', (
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

    expect(find.text('0-day streak'), findsWidgets);
    expect(find.text('0 / 150'), findsOneWidget);

    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('Start Reviewer'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Practice & Mock Exams'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No drills completed yet'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Verified Cloud Account'), findsOneWidget);
    expect(find.text('PRC LET Exam Track'), findsOneWidget);
    expect(find.text('Reset All Progress'), findsOneWidget);
  });

  testWidgets('3. Reading a module updates progress and starts 1-day streak', (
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

    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('GenEd'));
    await tester.pumpAndSettle();
    expect(find.text('5 shown'), findsOneWidget);

    await tester.ensureVisible(find.text('Purposive Communication & Literature'));
    await tester.tap(find.text('Purposive Communication & Literature'));
    await tester.pumpAndSettle();
    expect(find.text('High-Yield PRC Key Notes'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Mark Module Completed'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.tap(find.text('Mark Module Completed'));
    await tester.pumpAndSettle();

    expect(find.text('1-day streak'), findsWidgets);
    expect(find.textContaining('Completed'), findsWidgets);
  });

  testWidgets(
    '4. Practice Quiz -> Result enforces 75% benchmark & review-locks-retakes',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const BloomLptApp(
          showSplash: false,
          bypassAuthForTest: true,
          skipOnboardingForTest: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(find.text('Drill by PRC Subject Area (TOS)'), findsOneWidget);
      await tester.ensureVisible(find.text('Major: English'));
      await tester.tap(find.text('Major: English'));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 of 3'), findsOneWidget);
      expect(find.text('Instant: ON'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark), findsOneWidget);

      // Q1 correct is B -> Instant Rationale appears
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(find.text('Correct! Rationale'), findsOneWidget);

      // Advance to Q2, verify Previous button & Question Navigator
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();
      expect(find.text('Question 2 of 3'), findsOneWidget);
      expect(find.text('Previous'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.grid_view_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Question Navigator'), findsOneWidget);
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();

      // Q2 correct is A, Q3 correct is C
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish Drill'));
      await tester.pumpAndSettle();

      expect(find.text('Quiz Result'), findsOneWidget);
      expect(find.text('Great Job, Future Teacher!'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('2 retakes left'), findsOneWidget);

      await tester.ensureVisible(find.text('Review Quiz Result'));
      await tester.tap(find.text('Review Quiz Result'));
      await tester.pumpAndSettle();

      expect(find.text('Retakes locked'), findsWidgets);
      expect(find.text('Answer Review'), findsOneWidget);
    },
  );

  testWidgets('5. Retake Quiz decrements 2 retakes left -> 1 retake left', (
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

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Major: English'));
    await tester.tap(find.text('Major: English'));
    await tester.pumpAndSettle();

    // Answer D on all 3 -> 0% (below 50% PRC floor)
    for (var i = 0; i < 3; i++) {
      await tester.ensureVisible(find.text('D'));
      await tester.tap(find.text('D'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 2 ? 'Finish Drill' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    expect(find.textContaining('Below the 50% PRC floor'), findsOneWidget);
    expect(find.text('Retake Quiz (2 left)'), findsOneWidget);

    await tester.ensureVisible(find.text('Retake Quiz (2 left)'));
    await tester.tap(find.text('Retake Quiz (2 left)'));
    await tester.pumpAndSettle();

    const correctLetters = ['B', 'A', 'C'];
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text(correctLetters[i]));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 2 ? 'Finish Drill' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    expect(find.text('1 retake left'), findsOneWidget);
    expect(find.text('Retake Quiz (1 left)'), findsOneWidget);
  });

  test('6. Daily streak increments across consecutive days and resets on missed day',
      () {
    var fakeNow = DateTime(2026, 12, 1, 9, 0);
    final state = BloomAppState(nowProvider: () => fakeNow);

    expect(state.streakDays, 0);
    expect(state.bestStreakDays, 0);
    expect(state.studiedToday, isFalse);

    // Day 1: first study activity
    state.updateModuleProgress('mod_child_dev', 0.5);
    expect(state.streakDays, 1);
    expect(state.bestStreakDays, 1);
    expect(state.studiedToday, isTrue);

    // Day 1 later: should NOT double-count
    fakeNow = DateTime(2026, 12, 1, 20, 0);
    state.updateModuleProgress('mod_child_dev', 1.0);
    expect(state.streakDays, 1);

    // Day 2: consecutive day increments streak to 2
    fakeNow = DateTime(2026, 12, 2, 10, 0);
    expect(state.studiedToday, isFalse);
    state.reconcileStreakForToday();
    expect(state.streakDays, 1); // Still alive on Day 2 before studying
    state.updateModuleProgress('mod_assessment', 0.5);
    expect(state.streakDays, 2);
    expect(state.bestStreakDays, 2);
    expect(state.studiedToday, isTrue);

    // Skip Day 3 -> Day 4: streak expires to 0, bestStreakDays remains 2
    fakeNow = DateTime(2026, 12, 4, 8, 0);
    state.reconcileStreakForToday();
    expect(state.streakDays, 0);
    expect(state.bestStreakDays, 2);
    expect(state.studiedToday, isFalse);

    // Studying on Day 4 restarts streak at 1
    state.updateModuleProgress('mod_assessment', 1.0);
    expect(state.streakDays, 1);
    expect(state.bestStreakDays, 2);
    expect(state.studiedToday, isTrue);
  });

  testWidgets('7. Tapping streak pill opens 7-Day Daily Study Streak sheet', (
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

    await tester.tap(find.text('0-day streak').first);
    await tester.pumpAndSettle();

    expect(find.text('Daily Study Streak'), findsOneWidget);
    expect(find.text('Current Streak'), findsOneWidget);
    expect(find.text('Best Streak'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);
    expect(find.text('Study today'), findsOneWidget);
  });
}
