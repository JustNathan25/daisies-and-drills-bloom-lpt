import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/bloom_models.dart';

/// OS-level Android notification permission state, kept strictly separate from
/// Bloom LPT's in-app reminder preferences.
enum NotificationPermissionStatus {
  /// OS allows Bloom LPT to deliver notifications (both runtime permission on
  /// Android 13+ and app-level notification toggle are enabled).
  granted,

  /// Android 13+ runtime permission has not yet been requested.
  notDetermined,

  /// Android 13+ runtime permission was denied once and can still be requested.
  denied,

  /// Runtime permission cannot be requested again on Android 13+, or
  /// notifications are blocked at the app level in Android Settings (any API).
  permanentlyDenied,

  /// Non-Android or test environment without platform handler.
  unsupported;

  bool get isGranted => this == NotificationPermissionStatus.granted;
  bool get requiresSystemSettings =>
      this == NotificationPermissionStatus.permanentlyDenied;
  bool get canRequestRuntime =>
      this == NotificationPermissionStatus.notDetermined ||
      this == NotificationPermissionStatus.denied;
}

/// Platform bridge for the native Android "Today's Mini Drill" Home Screen Widget
/// and Daily Study Reminder notifications.
/// Gracefully no-ops in tests, web, or unsupported platforms.
class HomeWidgetBridge {
  static const MethodChannel _channel =
      MethodChannel('com.daisiesanddrills.bloom_lpt/home_widget');

  /// Pushes the active LPT question, an adaptive rotation pool, refresh interval,
  /// and theme/streak settings to the phone's home screen widget.
  static Future<bool> updateWidget({
    required LptQuestion question,
    required List<LptQuestion> rotationPool,
    required int refreshHours,
    required int streakDays,
    required bool showStreak,
    required bool darkMode,
    bool resetAnswer = false,
  }) async {
    try {
      final poolJson = jsonEncode(
        rotationPool
            .map(
              (q) => {
                'id': q.id,
                'prompt': q.prompt,
                'choices': q.choices,
                'correctIndex': q.correctIndex,
              },
            )
            .toList(growable: false),
      );
      final result = await _channel.invokeMethod<bool>('updateWidget', {
        'questionId': question.id,
        'questionText': question.prompt,
        'choices': question.choices,
        'correctIndex': question.correctIndex,
        'questionPoolJson': poolJson,
        'refreshHours': refreshHours,
        'streakDays': streakDays,
        'showStreak': showStreak,
        'darkMode': darkMode,
        'resetAnswer': resetAnswer,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Requests Android's native system "Add to Home screen" pin dialog (API 26+).
  static Future<bool> requestPinWidget() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestPinWidget');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Requests Android's native pin dialog for the 50-quote Lock/Home Screen
  /// Motivation Widget (API 26+).
  static Future<bool> requestPinMotivationWidget() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'requestPinMotivationWidget',
      );
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Checks if the user answered a question directly on the phone's Home Screen Widget
  /// while outside the app, returning `{questionId, isCorrect}` once and clearing it.
  static Future<({String questionId, bool isCorrect})?>
      consumePendingAnswer() async {
    try {
      final raw = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'consumePendingAnswer',
      );
      if (raw == null) return null;
      final qId = raw['questionId'] as String?;
      final isCorrect = raw['isCorrect'] as bool?;
      if (qId == null || qId.isEmpty || isCorrect == null) return null;
      return (questionId: qId, isCorrect: isCorrect);
    } catch (_) {
      return null;
    }
  }

  /// Schedules or cancels the native Android Daily Study Reminder notification.
  /// Never triggers a runtime permission prompt.
  /// When [cancelOnly] is true and [enabled] is false, cancels any pending
  /// alarm without erasing the user's saved reminder preference.
  static Future<bool> scheduleDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
    bool cancelOnly = false,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'scheduleDailyReminder',
        {
          'enabled': enabled,
          'hour': hour,
          'minute': minute,
          'cancelOnly': cancelOnly,
        },
      );
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Queries the structured OS-level Android notification permission status
  /// (combining POST_NOTIFICATIONS on Android 13+, prior request history,
  /// shouldShowRequestPermissionRationale, and NotificationManager.areNotificationsEnabled).
  static Future<NotificationPermissionStatus>
      getNotificationPermissionStatus() async {
    try {
      final raw = await _channel
          .invokeMethod<String>('getNotificationPermissionStatus');
      switch (raw) {
        case 'granted':
          return NotificationPermissionStatus.granted;
        case 'notDetermined':
          return NotificationPermissionStatus.notDetermined;
        case 'denied':
          return NotificationPermissionStatus.denied;
        case 'permanentlyDenied':
          return NotificationPermissionStatus.permanentlyDenied;
        default:
          return NotificationPermissionStatus.unsupported;
      }
    } catch (_) {
      return NotificationPermissionStatus.unsupported;
    }
  }

  /// Returns `true` if notifications are allowed, `false` if not granted or
  /// disabled at the app level, or `null` on unsupported/test platforms.
  static Future<bool?> checkNotificationPermission() async {
    try {
      return await _channel.invokeMethod<bool>('checkNotificationPermission');
    } catch (_) {
      return null;
    }
  }

  /// Shows the official Android system notification permission prompt on
  /// Android 13+ when appropriate. On Android 12 and below, never displays a
  /// runtime dialog and simply returns whether app notifications are enabled.
  static Future<bool> requestNotificationPermission() async {
    try {
      final result =
          await _channel.invokeMethod<bool>('requestNotificationPermission');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Opens the device's Android App Notification Settings screen for Bloom LPT.
  static Future<bool> openNotificationSettings() async {
    try {
      final result =
          await _channel.invokeMethod<bool>('openNotificationSettings');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Immediately fires a heads-up pop-up notification outside the app so the
  /// user can verify pop-up reminders are working.
  static Future<bool> sendTestNotification() async {
    try {
      final result = await _channel.invokeMethod<bool>('sendTestNotification');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}
