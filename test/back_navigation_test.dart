import 'package:bloom_lpt/main.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Android Back steps back naturally through visited tabs then requires double-back on Home',
    (WidgetTester tester) async {
      var systemPopCalled = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') {
          systemPopCalled++;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final state = BloomAppState();
      await state.loadFromStorage();
      await state.skipStarterChecklist();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildBloomTheme(),
          home: BloomMainShell(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      int currentTab() =>
          tester.widget<IndexedStack>(find.byType(IndexedStack)).index!;

      expect(currentTab(), 0);

      // Navigate Home (0) -> Learn (1) -> Practice (3)
      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();
      expect(currentTab(), 1);

      await tester.tap(find.text('Practice'));
      await tester.pumpAndSettle();
      expect(currentTab(), 3);

      // 1st Back: Practice (3) -> Learn (1)
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(currentTab(), 1);
      expect(systemPopCalled, 0);

      // 2nd Back: Learn (1) -> Home (0)
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(currentTab(), 0);
      expect(systemPopCalled, 0);

      // 3rd Back on Home: shows "Press back again to exit" (does NOT exit yet)
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Press back again to exit'), findsOneWidget);
      expect(systemPopCalled, 0);

      // 4th Back within 2s: exits app cleanly
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(systemPopCalled, 1);
    },
  );
}
