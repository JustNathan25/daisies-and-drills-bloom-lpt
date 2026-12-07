import 'dart:convert';
import 'package:bloom_lpt/main.dart';
import 'package:bloom_lpt/screens/settings_screen.dart';
import 'package:bloom_lpt/services/home_widget_bridge.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockNativeReminderPlatform {
  String permissionStatus = 'notDetermined';
  bool grantOnNextRequest = true;
  bool permanentlyDenyOnNextRequest = false;

  int requestPermissionCalls = 0;
  int openSettingsCalls = 0;
  int testNotificationCalls = 0;
  final List<Map<String, dynamic>> scheduleCalls = [];
  bool activeAlarmScheduled = false;
  int? scheduledHour;
  int? scheduledMinute;
  bool nativeSavedEnabled = false;

  static const MethodChannel _channel =
      MethodChannel('com.daisiesanddrills.bloom_lpt/home_widget');

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async {
      switch (call.method) {
        case 'getNotificationPermissionStatus':
          return permissionStatus;
        case 'checkNotificationPermission':
          return permissionStatus == 'granted';
        case 'requestNotificationPermission':
          requestPermissionCalls++;
          if (permissionStatus == 'granted') return true;
          if (grantOnNextRequest) {
            permissionStatus = 'granted';
            return true;
          }
          permissionStatus =
              permanentlyDenyOnNextRequest ? 'permanentlyDenied' : 'denied';
          return false;
        case 'openNotificationSettings':
          openSettingsCalls++;
          return true;
        case 'scheduleDailyReminder':
          final args = Map<String, dynamic>.from(
            (call.arguments as Map?) ?? const {},
          );
          scheduleCalls.add(args);
          final enabled = args['enabled'] == true;
          final cancelOnly = args['cancelOnly'] == true;
          final hour = (args['hour'] as num?)?.toInt() ?? 19;
          final minute = (args['minute'] as num?)?.toInt() ?? 0;
          if (enabled) {
            nativeSavedEnabled = true;
            if (permissionStatus == 'granted') {
              activeAlarmScheduled = true;
              scheduledHour = hour;
              scheduledMinute = minute;
              return true;
            }
            activeAlarmScheduled = false;
            return false;
          } else {
            if (!cancelOnly) {
              nativeSavedEnabled = false;
            }
            activeAlarmScheduled = false;
            return true;
          }
        case 'sendTestNotification':
          testNotificationCalls++;
          return permissionStatus == 'granted';
        default:
          return null;
      }
    });
  }

  void uninstall() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockNativeReminderPlatform platform;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    platform = _MockNativeReminderPlatform()..install();
  });

  tearDown(() {
    platform.uninstall();
  });

  group('Stage 8 — Study Reminders & Permission Separation (Unit)', () {
    test('Android 13+ granted: enables only Daily Study Reminder at 7:00 PM',
        () async {
      platform.permissionStatus = 'notDetermined';
      platform.grantOnNextRequest = true;

      final state = BloomAppState();
      await state.loadFromStorage();

      final status = await state.requestNotificationPermissionExplicitly();
      expect(status, NotificationPermissionStatus.granted);
      expect(platform.requestPermissionCalls, 1);

      await state.setStudyRemindersEnabled(true);
      expect(state.studyRemindersEnabled, isTrue);
      expect(state.studyReminderHour, 19);
      expect(state.studyReminderMinute, 0);
      expect(platform.activeAlarmScheduled, isTrue);
      expect(platform.scheduledHour, 19);
      expect(platform.scheduledMinute, 0);
    });

    test('Android 13+ denied & permanentlyDenied: never schedules or loops',
        () async {
      platform.permissionStatus = 'notDetermined';
      platform.grantOnNextRequest = false;
      platform.permanentlyDenyOnNextRequest = false;

      final state = BloomAppState();
      await state.loadFromStorage();

      final first = await state.requestNotificationPermissionExplicitly();
      expect(first, NotificationPermissionStatus.denied);
      expect(platform.requestPermissionCalls, 1);
      expect(platform.activeAlarmScheduled, isFalse);

      // Second explicit denial -> permanentlyDenied
      platform.permanentlyDenyOnNextRequest = true;
      final second = await state.requestNotificationPermissionExplicitly();
      expect(second, NotificationPermissionStatus.permanentlyDenied);
      expect(platform.requestPermissionCalls, 2);

      // Once permanentlyDenied, explicit request must NOT fire runtime prompt again.
      final third = await state.requestNotificationPermissionExplicitly();
      expect(third, NotificationPermissionStatus.permanentlyDenied);
      expect(platform.requestPermissionCalls, 2);
      expect(platform.activeAlarmScheduled, isFalse);
    });

    test('Android 12 and below: app-level blocked never requests runtime perm',
        () async {
      // On API < 33 with app notifications blocked, native returns permanentlyDenied.
      platform.permissionStatus = 'permanentlyDenied';

      final state = BloomAppState();
      await state.loadFromStorage();

      final status = await state.requestNotificationPermissionExplicitly();
      expect(status, NotificationPermissionStatus.permanentlyDenied);
      expect(platform.requestPermissionCalls, 0);
      expect(platform.activeAlarmScheduled, isFalse);
    });

    test('Revoking permission preserves preference & pauses; restoring resumes ONLY if enabled',
        () async {
      platform.permissionStatus = 'granted';
      final state = BloomAppState();
      await state.loadFromStorage();

      await state.setStudyReminderTime(20, 30, enableIfDisabled: true);
      expect(state.studyRemindersEnabled, isTrue);
      expect(platform.activeAlarmScheduled, isTrue);
      expect(platform.scheduledHour, 20);
      expect(platform.scheduledMinute, 30);

      // User revokes notifications in Android Settings.
      platform.permissionStatus = 'permanentlyDenied';
      await state.refreshNotificationPermissionAndSync();

      // Preference & time are preserved; alarm is cancelled; zero runtime prompt.
      expect(state.studyRemindersEnabled, isTrue);
      expect(state.studyReminderHour, 20);
      expect(state.studyReminderMinute, 30);
      expect(state.isDailyReminderPausedBySystem, isTrue);
      expect(platform.activeAlarmScheduled, isFalse);
      expect(platform.nativeSavedEnabled, isTrue);
      expect(platform.requestPermissionCalls, 0);

      // User restores permission in Android Settings -> resumes 8:30 PM reminder.
      platform.permissionStatus = 'granted';
      await state.refreshNotificationPermissionAndSync();
      expect(state.isDailyReminderPausedBySystem, isFalse);
      expect(platform.activeAlarmScheduled, isTrue);
      expect(platform.scheduledHour, 20);
      expect(platform.scheduledMinute, 30);
      expect(platform.requestPermissionCalls, 0);
    });

    test('Restoring permission does NOT enable reminders for users who had them disabled',
        () async {
      platform.permissionStatus = 'permanentlyDenied';
      final state = BloomAppState();
      await state.loadFromStorage();
      expect(state.studyRemindersEnabled, isFalse);

      // User restores permission in Android Settings.
      platform.permissionStatus = 'granted';
      await state.refreshNotificationPermissionAndSync();

      expect(state.studyRemindersEnabled, isFalse);
      expect(platform.activeAlarmScheduled, isFalse);
      expect(platform.scheduleCalls, isEmpty);
      expect(platform.requestPermissionCalls, 0);
    });

    test('Disabling reminder cancels pending alarm; changing time updates in place without prompting',
        () async {
      platform.permissionStatus = 'granted';
      final state = BloomAppState();
      await state.loadFromStorage();

      await state.setStudyRemindersEnabled(true);
      expect(platform.activeAlarmScheduled, isTrue);

      // Change time -> updates existing schedule without requesting permission.
      await state.setStudyReminderTime(6, 45);
      expect(state.studyReminderHour, 6);
      expect(state.studyReminderMinute, 45);
      expect(platform.scheduledHour, 6);
      expect(platform.scheduledMinute, 45);
      expect(platform.requestPermissionCalls, 0);

      // Disable -> explicitly cancels alarm and clears native saved enabled flag.
      await state.setStudyRemindersEnabled(false);
      expect(state.studyRemindersEnabled, isFalse);
      expect(platform.activeAlarmScheduled, isFalse);
      expect(platform.nativeSavedEnabled, isFalse);
    });

    test('Existing users with legacy SharedPreferences retain preferences & prompt state across restart',
        () async {
      SharedPreferences.setMockInitialValues({
        'bloom_lpt_user_state_v2': jsonEncode({
          'onboardingCompleted': true,
          'learnerName': 'Maria',
          'studyRemindersEnabled': true,
          'studyReminderHour': 21,
          'studyReminderMinute': 15,
          'notificationPromptShown': true,
        }),
      });
      platform.permissionStatus = 'granted';

      final state = BloomAppState();
      await state.loadFromStorage();
      await state.refreshNotificationPermissionAndSync();

      expect(state.studyRemindersEnabled, isTrue);
      expect(state.studyReminderHour, 21);
      expect(state.studyReminderMinute, 15);
      expect(state.notificationPromptShown, isTrue);
      expect(platform.activeAlarmScheduled, isTrue);
      expect(platform.scheduledHour, 21);
      expect(platform.scheduledMinute, 15);
      // Zero automatic permission requests on startup sync.
      expect(platform.requestPermissionCalls, 0);
    });
  });

  group('Stage 8 — Onboarding Spotlight -> Prompt & Settings UI (Widget)', () {
    testWidgets(
      'Spotlight tutorial completion shows exact Stage 8 copy; Not Now requests nothing',
      (WidgetTester tester) async {
        platform.permissionStatus = 'notDetermined';
        final state = BloomAppState();
        await state.loadFromStorage();
        await state.finishOnboardingIntoHomeTour();

        await tester.pumpWidget(
          MaterialApp(
            theme: buildBloomTheme(),
            home: BloomMainShell(appState: state),
          ),
        );
        await tester.pumpAndSettle();

        // Spotlight tutorial is visible first (Stage 8 must NOT interrupt it).
        expect(find.text('Skip Guide'), findsOneWidget);
        expect(find.text('A LITTLE REMINDER GOES A LONG WAY'), findsNothing);

        // Skipping or finishing the 4-step spotlight triggers Stage 8.
        await tester.tap(find.text('Skip Guide'));
        await tester.pumpAndSettle();

        expect(find.text('A LITTLE REMINDER GOES A LONG WAY'), findsOneWidget);
        expect(
          find.text(
            "Would you like a gentle reminder when it's time for your daily review?",
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Stay consistent with your LET preparation through gentle study reminders that help you maintain your learning routine.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'You can change your reminder preferences or turn them off anytime in Settings.',
          ),
          findsOneWidget,
        );
        expect(find.text('Enable Reminder'), findsOneWidget);
        expect(find.text('Not Now'), findsOneWidget);

        // Tap "Not Now" -> zero permission requests, zero alarms scheduled.
        await tester.tap(find.text('Not Now'));
        await tester.pumpAndSettle();

        expect(state.notificationPromptShown, isTrue);
        expect(state.studyRemindersEnabled, isFalse);
        expect(platform.requestPermissionCalls, 0);
        expect(platform.scheduleCalls, isEmpty);
      },
    );

    testWidgets(
      'Android 12 and below (already granted OS perm) still shows Stage 8 and Enable Reminder schedules 7:00 PM without runtime prompt',
      (WidgetTester tester) async {
        platform.permissionStatus = 'granted';
        final state = BloomAppState();
        await state.loadFromStorage();
        await state.finishOnboardingIntoHomeTour();

        await tester.pumpWidget(
          MaterialApp(
            theme: buildBloomTheme(),
            home: BloomMainShell(appState: state),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Skip Guide'));
        await tester.pumpAndSettle();

        expect(find.text('Enable Reminder'), findsOneWidget);
        await tester.tap(find.text('Enable Reminder'));
        await tester.pumpAndSettle();

        expect(state.studyRemindersEnabled, isTrue);
        expect(state.studyReminderHour, 19);
        expect(state.studyReminderMinute, 0);
        expect(platform.requestPermissionCalls, 0);
        expect(platform.activeAlarmScheduled, isTrue);
      },
    );

    testWidgets(
      'Settings screen shows Paused — Notifications Off in Android Settings and Open Android Settings when revoked',
      (WidgetTester tester) async {
        platform.permissionStatus = 'granted';
        final state = BloomAppState();
        await state.loadFromStorage();
        await state.setStudyRemindersEnabled(true);

        // Simulate user revoking permission in Android Settings.
        platform.permissionStatus = 'permanentlyDenied';

        await tester.pumpWidget(
          MaterialApp(
            theme: buildBloomTheme(),
            home: SettingsScreen(
              appState: state,
              onExitPreviewToAuth: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Notifications & Study Reminders'), findsOneWidget);
        expect(
          find.text('Paused — Notifications Off in Android Settings'),
          findsOneWidget,
        );
        expect(find.text('Open Android Settings'), findsOneWidget);
        // Send Test Pop-up must NOT be shown when notifications are blocked.
        expect(find.text('Send Test Pop-up'), findsNothing);
        // Saved preference remains preserved as true.
        expect(state.studyRemindersEnabled, isTrue);

        await tester.ensureVisible(find.text('Open Android Settings'));
        await tester.tap(find.text('Open Android Settings'));
        await tester.pumpAndSettle();
        expect(platform.openSettingsCalls, 1);
      },
    );
  });
}
