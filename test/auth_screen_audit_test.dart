import 'dart:io';
import 'package:bloom_lpt/screens/auth_screen.dart';
import 'package:bloom_lpt/services/supabase_sync_service.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthSyncService extends SupabaseSyncService {
  Object? nextSignInError;
  int resendCalls = 0;

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    if (nextSignInError != null) throw nextSignInError!;
    return AuthResponse();
  }

  @override
  Future<void> resendSignupOtp({required String email}) async {
    resendCalls++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Sign In validates full email format and shows friendly offline error instead of raw SocketException',
    (WidgetTester tester) async {
      final fakeSync = _FakeAuthSyncService()
        ..nextSignInError = const SocketException('Failed host lookup');
      final state = BloomAppState(syncService: fakeSync);
      await state.loadFromStorage();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildBloomTheme(),
          home: AuthScreen(
            appState: state,
            onAuthenticated: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Malformed email like "user@" must be caught client-side
      final emailField = find.byType(TextField).first;
      final passwordField = find.byType(TextField).at(1);
      await tester.enterText(emailField, 'user@');
      await tester.enterText(passwordField, 'Password1!');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email address.'), findsOneWidget);

      // Valid email with offline SocketException shows friendly offline copy (no raw hostname)
      await tester.enterText(emailField, 'teacher@school.edu.ph');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'You appear to be offline. Please check your internet connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('SocketException'), findsNothing);
    },
  );

  testWidgets(
    'Unconfirmed email routes to OTP screen and Resend code enforces 60s cooldown',
    (WidgetTester tester) async {
      final fakeSync = _FakeAuthSyncService()
        ..nextSignInError = const AuthException('Email not confirmed');
      final state = BloomAppState(syncService: fakeSync);
      await state.loadFromStorage();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildBloomTheme(),
          home: AuthScreen(
            appState: state,
            onAuthenticated: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).first,
        'teacher@school.edu.ph',
      );
      await tester.enterText(find.byType(TextField).at(1), 'Password1!');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm your email'), findsOneWidget);
      expect(find.text('Resend code'), findsOneWidget);

      await tester.ensureVisible(find.text('Resend code'));
      await tester.tap(find.text('Resend code'));
      await tester.pump();

      expect(fakeSync.resendCalls, 1);
      expect(find.textContaining('Resend in '), findsOneWidget);
    },
  );
}
