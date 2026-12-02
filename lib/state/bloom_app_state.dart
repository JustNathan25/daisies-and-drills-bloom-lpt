import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';

/// Persistent, zero-pre-data state store for Daisies & Drills: Bloom LPT.
/// Every new learner starts from scratch (0 streak, 0 drills, 0% readiness)
/// and builds authentic progress saved locally via SharedPreferences.
class BloomAppState extends ChangeNotifier {
  static const String _storageKey = 'bloom_lpt_user_state_v1';

  bool _isLoaded = false;
  bool _onboardingCompleted = false;

  String _learnerName = '';
  LptLevel _level = LptLevel.secondary;
  String _major = 'English';
  DateTime _targetExamDate = DateTime.now().add(const Duration(days: 60));

  int _streakDays = 0;
  String? _lastStudyDateYmd;
  int _drillsCompleted = 0;
  final int _weeklyDrillGoal = 150;

  final Map<String, double> _moduleProgress = {};
  final Set<String> _savedModuleIds = {};
  final Set<String> _bookmarkedIds = {};
  final Set<String> _incorrectIds = {};
  final List<QuizSessionRecord> _sessions = [];

  // Running mastery stats per subject (total correct / total attempted)
  final Map<LptSubject, int> _subjectCorrect = {};
  final Map<LptSubject, int> _subjectAttempted = {};

  bool get isLoaded => _isLoaded;
  bool get onboardingCompleted => _onboardingCompleted;

  String get learnerName =>
      _learnerName.trim().isEmpty ? 'Future Teacher' : _learnerName.trim();
  LptLevel get level => _level;
  String get major => _major;
  String get trackSummary => _level == LptLevel.elementary
      ? 'Elementary (BEEd)'
      : 'Secondary (BSEd) • $_major';

  DateTime get targetExamDate => _targetExamDate;
  int get streakDays => _streakDays;
  int get drillsCompleted => _drillsCompleted;
  int get weeklyDrillGoal => _weeklyDrillGoal;

  int get daysUntilExam {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      _targetExamDate.year,
      _targetExamDate.month,
      _targetExamDate.day,
    );
    final diff = target.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  List<LptSubject> get activeSubjects => _level.activeSubjects;

  List<StudyModule> get modules {
    final active = activeSubjects.toSet();
    return LptContentBank.modules
        .where((m) => active.contains(m.subject))
        .map(
          (m) => m.copyWith(
            progress: _moduleProgress[m.id] ?? 0.0,
            isSaved: _savedModuleIds.contains(m.id),
          ),
        )
        .toList();
  }

  List<LptQuestion> get allQuestions {
    final active = activeSubjects.toSet();
    return LptContentBank.questions
        .where((q) => active.contains(q.subject))
        .toList();
  }

  List<QuizSessionRecord> get recentSessions => List.unmodifiable(_sessions);

  int? get avgMockScore {
    final timed = _sessions.where((s) => s.isTimedExam).toList();
    if (timed.isEmpty) {
      if (_sessions.isEmpty) return null;
      final sum = _sessions.fold<int>(0, (acc, s) => acc + s.scorePercent);
      return (sum / _sessions.length).round();
    }
    final sum = timed.fold<int>(0, (acc, s) => acc + s.scorePercent);
    return (sum / timed.length).round();
  }

  /// Subject mastery percentage (null if the learner hasn't answered any items yet).
  int? masteryFor(LptSubject subject) {
    final attempted = _subjectAttempted[subject] ?? 0;
    if (attempted == 0) return null;
    final correct = _subjectCorrect[subject] ?? 0;
    return ((correct / attempted) * 100).round().clamp(0, 100);
  }

  /// Official PRC LET Weighted General Average across active subjects.
  /// Returns 0 if no drills have been completed yet.
  int get overallReadiness {
    double weightedSum = 0;
    double weightUsed = 0;
    for (final subject in activeSubjects) {
      final score = masteryFor(subject);
      if (score != null) {
        final w = _level.weightFor(subject);
        weightedSum += score * w;
        weightUsed += w;
      }
    }
    if (weightUsed == 0) return 0;
    return (weightedSum / weightUsed).round();
  }

  /// True if any attempted subject is currently below the PRC 50% floor rule.
  bool get hasSubjectBelowFloor {
    for (final subject in activeSubjects) {
      final score = masteryFor(subject);
      if (score != null && score < 50) return true;
    }
    return false;
  }

  LptSubject get weakestSubject {
    LptSubject? weakest;
    int lowestScore = 101;
    for (final subject in activeSubjects) {
      final score = masteryFor(subject) ?? 0;
      if (score < lowestScore) {
        lowestScore = score;
        weakest = subject;
      }
    }
    return weakest ?? LptSubject.profEd;
  }

  StudyModule get continueReadingModule {
    final list = modules;
    return list.firstWhere(
      (m) => m.progress > 0 && !m.isCompleted,
      orElse: () => list.firstWhere(
        (m) => !m.isCompleted,
        orElse: () => list.first,
      ),
    );
  }

  int get bookmarkedCount => bookmarkedQuestions.length;
  int get incorrectCount => incorrectQuestions.length;

  bool isBookmarked(String questionId) => _bookmarkedIds.contains(questionId);

  List<LptQuestion> get bookmarkedQuestions =>
      allQuestions.where((q) => _bookmarkedIds.contains(q.id)).toList();

  List<LptQuestion> get incorrectQuestions =>
      allQuestions.where((q) => _incorrectIds.contains(q.id)).toList();

  List<LptQuestion> questionsForSubject(LptSubject? subject) {
    if (subject == null) return List<LptQuestion>.from(allQuestions);
    return allQuestions.where((q) => q.subject == subject).toList();
  }

  /// Loads persisted user state from SharedPreferences.
  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _onboardingCompleted = map['onboardingCompleted'] as bool? ?? false;
        _learnerName = map['learnerName'] as String? ?? '';
        final levelName = map['level'] as String?;
        _level = LptLevel.values.firstWhere(
          (l) => l.name == levelName,
          orElse: () => LptLevel.secondary,
        );
        _major = map['major'] as String? ?? 'English';
        final examIso = map['targetExamDate'] as String?;
        if (examIso != null) {
          _targetExamDate = DateTime.tryParse(examIso) ?? _targetExamDate;
        }
        _streakDays = (map['streakDays'] as num?)?.toInt() ?? 0;
        _lastStudyDateYmd = map['lastStudyDateYmd'] as String?;
        _drillsCompleted = (map['drillsCompleted'] as num?)?.toInt() ?? 0;

        final modProg = map['moduleProgress'] as Map<String, dynamic>?;
        if (modProg != null) {
          _moduleProgress
            ..clear()
            ..addEntries(
              modProg.entries.map(
                (e) => MapEntry(e.key, (e.value as num).toDouble()),
              ),
            );
        }

        _savedModuleIds
          ..clear()
          ..addAll(((map['savedModuleIds'] as List?) ?? []).cast<String>());
        _bookmarkedIds
          ..clear()
          ..addAll(((map['bookmarkedIds'] as List?) ?? []).cast<String>());
        _incorrectIds
          ..clear()
          ..addAll(((map['incorrectIds'] as List?) ?? []).cast<String>());

        final rawSessions = (map['sessions'] as List?) ?? [];
        _sessions
          ..clear()
          ..addAll(
            rawSessions.map(
              (item) => QuizSessionRecord.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            ),
          );

        final corr = map['subjectCorrect'] as Map<String, dynamic>?;
        final att = map['subjectAttempted'] as Map<String, dynamic>?;
        _subjectCorrect.clear();
        _subjectAttempted.clear();
        for (final s in LptSubject.values) {
          if (corr != null && corr[s.name] != null) {
            _subjectCorrect[s] = (corr[s.name] as num).toInt();
          }
          if (att != null && att[s.name] != null) {
            _subjectAttempted[s] = (att[s.name] as num).toInt();
          }
        }
      }
    } catch (_) {
      // Fallback safely to fresh zero-state if storage is unavailable
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'onboardingCompleted': _onboardingCompleted,
        'learnerName': _learnerName,
        'level': _level.name,
        'major': _major,
        'targetExamDate': _targetExamDate.toIso8601String(),
        'streakDays': _streakDays,
        'lastStudyDateYmd': _lastStudyDateYmd,
        'drillsCompleted': _drillsCompleted,
        'moduleProgress': _moduleProgress,
        'savedModuleIds': _savedModuleIds.toList(),
        'bookmarkedIds': _bookmarkedIds.toList(),
        'incorrectIds': _incorrectIds.toList(),
        'sessions': _sessions.take(30).map((s) => s.toJson()).toList(),
        'subjectCorrect': {
          for (final e in _subjectCorrect.entries) e.key.name: e.value,
        },
        'subjectAttempted': {
          for (final e in _subjectAttempted.entries) e.key.name: e.value,
        },
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {
      // Ignore storage write errors in non-persistent environments
    }
  }

  void _touchDailyStreak() {
    final now = DateTime.now();
    final todayYmd =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (_lastStudyDateYmd == todayYmd) return;

    if (_lastStudyDateYmd != null) {
      final parts = _lastStudyDateYmd!.split('-');
      if (parts.length == 3) {
        final last = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        final today = DateTime(now.year, now.month, now.day);
        if (today.difference(last).inDays == 1) {
          _streakDays++;
        } else {
          _streakDays = 1;
        }
      } else {
        _streakDays = 1;
      }
    } else {
      _streakDays = 1;
    }
    _lastStudyDateYmd = todayYmd;
  }

  Future<void> completeOnboarding({
    required String learnerName,
    required LptLevel level,
    required String major,
    required DateTime targetExamDate,
  }) async {
    _learnerName = learnerName.trim();
    _level = level;
    _major = major;
    _targetExamDate = targetExamDate;
    _onboardingCompleted = true;
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> updateProfile({
    String? learnerName,
    LptLevel? level,
    String? major,
    DateTime? targetExamDate,
  }) async {
    if (learnerName != null) _learnerName = learnerName.trim();
    if (level != null) _level = level;
    if (major != null) _major = major;
    if (targetExamDate != null) _targetExamDate = targetExamDate;
    notifyListeners();
    await _saveToStorage();
  }

  void toggleBookmark(String questionId) {
    if (_bookmarkedIds.contains(questionId)) {
      _bookmarkedIds.remove(questionId);
    } else {
      _bookmarkedIds.add(questionId);
    }
    notifyListeners();
    _saveToStorage();
  }

  void updateModuleProgress(String moduleId, double progress) {
    _moduleProgress[moduleId] = progress.clamp(0.0, 1.0);
    if (progress > 0) _touchDailyStreak();
    notifyListeners();
    _saveToStorage();
  }

  void toggleModuleSaved(String moduleId) {
    if (_savedModuleIds.contains(moduleId)) {
      _savedModuleIds.remove(moduleId);
    } else {
      _savedModuleIds.add(moduleId);
    }
    notifyListeners();
    _saveToStorage();
  }

  void recordQuizResult(QuizAttemptResult result) {
    _drillsCompleted += result.totalItems;
    _touchDailyStreak();

    for (final q in result.questions) {
      final selected = result.selectedAnswers[q.id];
      _subjectAttempted[q.subject] = (_subjectAttempted[q.subject] ?? 0) + 1;
      if (selected == q.correctIndex) {
        _subjectCorrect[q.subject] = (_subjectCorrect[q.subject] ?? 0) + 1;
        _incorrectIds.remove(q.id);
      } else {
        _incorrectIds.add(q.id);
      }
    }

    _sessions.insert(
      0,
      QuizSessionRecord(
        id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
        title: result.title,
        timestampIso: DateTime.now().toIso8601String(),
        totalItems: result.totalItems,
        correctCount: result.correctCount,
        scorePercent: result.scorePercent,
        isTimedExam: result.isTimedExam,
        subjectName: result.subject?.name,
      ),
    );
    notifyListeners();
    _saveToStorage();
  }

  /// Wipes all progress and returns the app to a completely fresh first-time state.
  Future<void> resetAllProgress({bool resetOnboarding = false}) async {
    _streakDays = 0;
    _lastStudyDateYmd = null;
    _drillsCompleted = 0;
    _moduleProgress.clear();
    _savedModuleIds.clear();
    _bookmarkedIds.clear();
    _incorrectIds.clear();
    _sessions.clear();
    _subjectCorrect.clear();
    _subjectAttempted.clear();
    if (resetOnboarding) {
      _onboardingCompleted = false;
      _learnerName = '';
    }
    notifyListeners();
    await _saveToStorage();
  }
}
