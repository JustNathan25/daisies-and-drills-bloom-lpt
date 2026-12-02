import 'package:bloom_lpt/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('1. Intro Splash Screen renders and enters Home Dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BloomLptApp(showSplash: true));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Daisies & Drills'), findsOneWidget);
    expect(find.text('Bloom LPT'), findsOneWidget);
    expect(find.text('Replay'), findsOneWidget);

    await tester.tap(find.text('Enter Study Hub'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, future teacher!'), findsOneWidget);
  });

  testWidgets('2. All 5 bottom navigation tabs render cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BloomLptApp(showSplash: false));
    await tester.pumpAndSettle();

    // Home
    expect(find.text('Welcome back, future teacher!'), findsOneWidget);
    expect(find.text('Start Daily 15-Item Drill'), findsOneWidget);

    // Review (Study Materials Library)
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('Resume Reviewer'), findsOneWidget);

    // Quiz (Quiz Hub)
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Practice & Mock Exams'), findsOneWidget);
    expect(find.text('Timed LPT Mock Examination'), findsOneWidget);

    // Progress (My Progress)
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Overall Readiness'), findsOneWidget);
    expect(find.text('Professional Education (ProfEd)'), findsOneWidget);

    // Profile
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Target LPT Exam Date'), findsOneWidget);
    expect(find.text('Replay Intro Splash Screen'), findsOneWidget);
  });

  testWidgets('3. Study Materials filters and interactive module reader work', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BloomLptApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();

    // Filter by GenEd
    await tester.tap(find.text('GenEd'));
    await tester.pumpAndSettle();
    expect(find.text('2 shown'), findsOneWidget);
    expect(find.text('Purposive Communication'), findsOneWidget);
    expect(find.text('Readings in Philippine History'), findsOneWidget);

    // Open module reader and mark completed
    await tester.ensureVisible(find.text('Purposive Communication'));
    await tester.tap(find.text('Purposive Communication'));
    await tester.pumpAndSettle();
    expect(find.text('High-Yield Key Notes'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Mark Module Completed'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.tap(find.text('Mark Module Completed'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Completed'), findsWidgets);
  });

  testWidgets(
    '4. Practice Quiz -> Result enforces 75% benchmark & review-locks-retakes',
    (WidgetTester tester) async {
      await tester.pumpWidget(const BloomLptApp(showSplash: false));
      await tester.pumpAndSettle();

      // Open Quiz tab and start Specialization Practice Quiz (3 items)
      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Specialization'));
      await tester.tap(find.text('Specialization'));
      await tester.pumpAndSettle();

      // Question 1 of 3 — answer correctly (choice B)
      expect(find.text('Question 1 of 3'), findsOneWidget);
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();

      // Question 2 of 3 — answer correctly (choice B)
      expect(find.text('Question 2 of 3'), findsOneWidget);
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();

      // Question 3 of 3 — answer correctly (choice B) and finish
      expect(find.text('Question 3 of 3'), findsOneWidget);
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish Drill'));
      await tester.pumpAndSettle();

      // Verify Quiz Result screen (100% passed benchmark, 2 retakes left)
      expect(find.text('Quiz Result'), findsOneWidget);
      expect(find.text('Great Job, Future Teacher!'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('2 retakes left'), findsOneWidget);
      expect(find.text('Retake Quiz (2 left)'), findsOneWidget);

      // Tap Review Quiz Result -> locks retakes & reveals Answer Review
      await tester.ensureVisible(find.text('Review Quiz Result'));
      await tester.tap(find.text('Review Quiz Result'));
      await tester.pumpAndSettle();

      expect(find.text('Retakes locked'), findsWidgets);
      expect(find.text('Answer Review'), findsOneWidget);
      expect(find.text('Retakes Locked'), findsOneWidget);
    },
  );

  testWidgets('5. Retake Quiz decrements remaining retakes from 2 to 1', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BloomLptApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Specialization'));
    await tester.tap(find.text('Specialization'));
    await tester.pumpAndSettle();

    // Complete 3 questions quickly
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 2 ? 'Finish Drill' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Retake Quiz (2 left)'), findsOneWidget);

    // Start retake
    await tester.ensureVisible(find.text('Retake Quiz (2 left)'));
    await tester.tap(find.text('Retake Quiz (2 left)'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 3'), findsOneWidget);

    // Complete retake
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 2 ? 'Finish Drill' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    expect(find.text('1 retake left'), findsOneWidget);
    expect(find.text('Retake Quiz (1 left)'), findsOneWidget);
  });

  testWidgets('6. Progress screen Drill Weakest Topic launches focused drill', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BloomLptApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    expect(
      find.text('Drill Weakest Topic (Specialization)'),
      findsOneWidget,
    );
    await tester.tap(find.text('Drill Weakest Topic (Specialization)'));
    await tester.pumpAndSettle();

    expect(find.text('Specialization Focus Drill'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);

    // Toggle bookmark off and verify icon switches to bookmark_border
    await tester.tap(find.byIcon(Icons.bookmark));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
  });
}
