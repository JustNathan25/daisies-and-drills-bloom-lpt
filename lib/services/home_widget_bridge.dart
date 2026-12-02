import 'package:flutter/services.dart';
import '../models/bloom_models.dart';

/// Platform bridge for the native Android "Today's Mini Drill" Home Screen Widget.
/// Gracefully no-ops in tests, web, or unsupported platforms.
class HomeWidgetBridge {
  static const MethodChannel _channel =
      MethodChannel('com.daisiesanddrills.bloom_lpt/home_widget');

  /// Pushes the active LPT question + widget settings to the phone's home screen widget.
  static Future<bool> updateWidget({
    required LptQuestion question,
    required int streakDays,
    required bool showStreak,
    required bool darkMode,
    bool resetAnswer = false,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('updateWidget', {
        'questionId': question.id,
        'questionText': question.prompt,
        'choices': question.choices,
        'correctIndex': question.correctIndex,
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
}
