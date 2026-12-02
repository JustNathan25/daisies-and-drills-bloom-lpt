import 'package:bloom_lpt/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Bloom LPT Dashboard and 5-tab navigation render properly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BloomLptApp(showSplash: false));
    await tester.pumpAndSettle();

    // Home Dashboard greeting & primary CTA
    expect(find.text('Welcome back, future teacher!'), findsOneWidget);
    expect(find.text('Start Daily 15-Item Drill'), findsOneWidget);
    expect(find.text('6-day streak'), findsWidgets);

    // Switch to Review tab (Study Materials Library)
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('Resume Reviewer'), findsOneWidget);
    expect(find.text('Facilitating Learner-Centered Teaching'), findsWidgets);

    // Switch to Progress tab (My Progress)
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Overall Readiness'), findsOneWidget);
    expect(find.text('Professional Education (ProfEd)'), findsOneWidget);
  });
}
