import 'package:bloom_lpt/main.dart';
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
    expect(find.text('4 shown'), findsOneWidget);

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
      await tester.ensureVisible(find.text('Area of Specialization (Major)'));
      await tester.tap(find.text('Area of Specialization (Major)'));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 of 8'), findsOneWidget);
      expect(find.text('Instant: ON'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark), findsOneWidget);

      // Select B on Question 1 -> Instant Rationale should appear!
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(find.text('Correct! Rationale'), findsOneWidget);

      // Advance to Question 2, verify Previous button works
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();
      expect(find.text('Question 2 of 8'), findsOneWidget);
      expect(find.text('Previous'), findsOneWidget);

      // Open Question Navigator and jump to Question 2
      await tester.tap(find.byIcon(Icons.grid_view_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Question Navigator'), findsOneWidget);
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();

      // Finish remaining questions 2..8
      for (var i = 1; i < 8; i++) {
        await tester.tap(find.text('B'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(i == 7 ? 'Finish Drill' : 'Next Question'));
        await tester.pumpAndSettle();
      }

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
    await tester.ensureVisible(find.text('Area of Specialization (Major)'));
    await tester.tap(find.text('Area of Specialization (Major)'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 8; i++) {
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 7 ? 'Finish Drill' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    expect(find.textContaining('Below the 50% PRC floor'), findsOneWidget);
    expect(find.text('Retake Quiz (2 left)'), findsOneWidget);

    await tester.ensureVisible(find.text('Retake Quiz (2 left)'));
    await tester.tap(find.text('Retake Quiz (2 left)'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 8; i++) {
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 7 ? 'Finish Drill' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    expect(find.text('1 retake left'), findsOneWidget);
    expect(find.text('Retake Quiz (1 left)'), findsOneWidget);
  });
}
