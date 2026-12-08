import 'package:bloom_lpt/screens/splash_screen.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('IntroSplashScreen respects Dark Mode colorScheme surface',
      (WidgetTester tester) async {
    final darkTheme = buildBloomDarkTheme();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme(),
        darkTheme: darkTheme,
        themeMode: ThemeMode.dark,
        home: const IntroSplashScreen(
          progress: 0.6,
          statusText: 'Preparing your daily drills...',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, darkTheme.colorScheme.surface);
    expect(find.text('Daisies & Drills'), findsOneWidget);
    expect(find.text('Bloom LPT'), findsOneWidget);
    expect(find.text('Preparing your daily drills...'), findsOneWidget);
  });

  testWidgets('IntroSplashScreen handles tiny split-screen height without BoxConstraints error',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 48);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme(),
        home: const IntroSplashScreen(
          progress: 1.0,
          statusText: 'Ready to bloom!',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Ready to bloom!'), findsOneWidget);
  });
}
