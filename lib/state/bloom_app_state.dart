import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../services/supabase_sync_service.dart';

/// Persistent, offline-first state store for Daisies & Drills: Bloom LPT.
/// Starts at zero pre-data for every new learner, persists locally via
/// SharedPreferences, and automatically syncs with Supabase when signed in.
class BloomAppState extends ChangeNotifier {
  BloomAppState({
    SupabaseSyncService? syncService,
    DateTime Function()? nowProvider,
  })  : _sync = syncService ?? SupabaseSyncService(),
        _now = nowProvider ?? DateTime.now;

  static const String _storageKey = 'bloom_lpt_user_state_v1';

  final SupabaseSyncService _sync;
  final DateTime Function() _now;

  bool _isLoaded = false;
  bool _onboardingCompleted = false;
  bool _isSyncing = false;
  String? _lastSyncError;

  String _learnerName = '';
  LptLevel _level = LptLevel.secondary;
  String _major = 'English';
  DateTime _targetExamDate = DateTime.now().add(const Duration(days: 60));

  int _streakDays = 0;
  int _bestStreakDays = 0;
  String? _lastStudyDateYmd;
  final Set<String> _studyDatesYmd = {};
  int _drillsCompleted = 0;
  final int _weeklyDrillGoal = 150;

  final Map<String, double> _moduleProgress = {};
  final Set<String> _savedModuleIds = {};
  final Set<String> _bookmarkedIds = {};
  final Set<String> _incorrectIds = {};
  final List<QuizSessionRecord> _sessions = [];

  final Map<LptSubject, int> _subjectCorrect = {};
  final Map<LptSubject, int> _subjectAttempted = {};

  bool get isLoaded => _isLoaded;
  bool get onboardingCompleted => _onboardingCompleted;
  bool get isSignedIn => _sync.isSignedIn;
  bool get isSyncing => _isSyncing;
  String? get userEmail => _sync.userEmail;
  String? get lastSyncError => _lastSyncError;

  String get learnerName =>
      _learnerName.trim().isEmpty ? 'Future Teacher' : _learnerName.trim();
  LptLevel get level => _level;
  String get major => _major;
  String get trackSummary => _level == LptLevel.elementary
      ? 'Elementary (BEEd)'
      : 'Secondary (BSEd) • $_major';

  DateTime get targetExamDate => _targetExamDate;
  int get streakDays => _streakDays;
  int get bestStreakDays => _bestStreakDays;
  int get drillsCompleted => _drillsCompleted;
  int get weeklyDrillGoal => _weeklyDrillGoal;

  String _formatYmd(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  DateTime? _parseYmd(String? ymd) {
    if (ymd == null) return null;
    final parts = ymd.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  bool get studiedToday => _lastStudyDateYmd == _formatYmd(_now());

  /// Returns the last 7 calendar days ending today for the streak calendar UI.
  List<({String dayLetter, String ymd, bool completed, bool isToday})>
      get last7DaysActivity {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final date = today.subtract(Duration(days: 6 - i));
      final ymd = _formatYmd(date);
      return (
        dayLetter: letters[date.weekday - 1],
        ymd: ymd,
        completed: _studyDatesYmd.contains(ymd),
        isToday: i == 6,
      );
    });
  }

  /// Checks whether the learner missed a calendar day and resets an expired streak to 0.
  void reconcileStreakForToday() {
    if (_streakDays == 0 || _lastStudyDateYmd == null) return;
    final last = _parseYmd(_lastStudyDateYmd);
    if (last == null) return;
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final gapDays = today.difference(last).inDays;
    if (gapDays > 1) {
      _streakDays = 0;
      notifyListeners();
      _saveToStorage();
      _syncProfileInBackground();
    }
  }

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
        .where(
          (m) =>
              active.contains(m.subject) &&
              (m.majorTag == null || m.majorTag == _major),
        )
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
        .where(
          (q) =>
              active.contains(q.subject) &&
              (q.majorTag == null || q.majorTag == _major),
        )
        .toList();
  }

  /// Distinct PRC TOS subject areas / clusters for a given exam component.
  List<String> subCategoriesFor(LptSubject? subject) {
    final pool = subject == null ? allQuestions : questionsForSubject(subject);
    final seen = <String>{};
    final result = <String>[];
    for (final q in pool) {
      if (seen.add(q.subCategory)) {
        result.add(q.subCategory);
      }
    }
    return result;
  }

  List<LptQuestion> questionsForSubCategory(String subCategory) {
    return allQuestions.where((q) => q.subCategory == subCategory).toList();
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

  int? masteryFor(LptSubject subject) {
    final attempted = _subjectAttempted[subject] ?? 0;
    if (attempted == 0) return null;
    final correct = _subjectCorrect[subject] ?? 0;
    return ((correct / attempted) * 100).round().clamp(0, 100);
  }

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
        _bestStreakDays = (map['bestStreakDays'] as num?)?.toInt() ?? _streakDays;
        _lastStudyDateYmd = map['lastStudyDateYmd'] as String?;
        _studyDatesYmd
          ..clear()
          ..addAll(((map['studyDatesYmd'] as List?) ?? []).cast<String>());
        if (_lastStudyDateYmd != null) {
          _studyDatesYmd.add(_lastStudyDateYmd!);
        }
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
      // Fallback safely to fresh zero-state
    } finally {
      _isLoaded = true;
      reconcileStreakForToday();
      notifyListeners();
    }

    if (_sync.isSignedIn) {
      unawaited(syncWithCloud());
    }
  }

  /// Creates a new Supabase account and triggers an email confirmation code.
  /// Returns true if email OTP confirmation is required before entering the app.
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final res = await _sync.signUp(email: email, password: password);
    if (res.session != null) {
      await syncWithCloud(preferLocalIfCloudEmpty: false);
      notifyListeners();
      return false;
    }
    return true;
  }

  /// Verifies the 6-digit email confirmation code sent by Supabase.
  Future<void> verifySignupCode({
    required String email,
    required String code,
  }) async {
    await _sync.verifySignupOtp(email: email, token: code);
    await syncWithCloud(preferLocalIfCloudEmpty: false);
    notifyListeners();
  }

  /// Resends the email confirmation code for a pending sign-up.
  Future<void> resendSignupCode({required String email}) async {
    await _sync.resendSignupOtp(email: email);
  }

  /// Signs in with Email/Password and pulls existing cloud progress.
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _sync.signIn(email: email, password: password);
    await syncWithCloud(preferLocalIfCloudEmpty: false);
    notifyListeners();
  }

  /// Signs out of Supabase and clears local cached user state so the next
  /// user starts cleanly on the Auth screen.
  Future<void> signOut() async {
    await _sync.signOut();
    _onboardingCompleted = false;
    _learnerName = '';
    _streakDays = 0;
    _bestStreakDays = 0;
    _lastStudyDateYmd = null;
    _studyDatesYmd.clear();
    _drillsCompleted = 0;
    _moduleProgress.clear();
    _savedModuleIds.clear();
    _bookmarkedIds.clear();
    _incorrectIds.clear();
    _sessions.clear();
    _subjectCorrect.clear();
    _subjectAttempted.clear();
    await _saveToStorage();
    notifyListeners();
  }

  /// Two-way sync: pulls cloud snapshot if present, or uploads local guest progress.
  Future<void> syncWithCloud({bool preferLocalIfCloudEmpty = true}) async {
    if (!_sync.isSignedIn) return;
    _isSyncing = true;
    _lastSyncError = null;
    notifyListeners();

    try {
      final snapshot = await _sync.pullCloudState();
      if (snapshot != null && snapshot.hasAnyData) {
        final profile = snapshot.profile;
        if (profile != null) {
          _learnerName = profile['learner_name'] as String? ?? _learnerName;
          final levelStr = profile['lpt_level'] as String?;
          _level = LptLevel.values.firstWhere(
            (l) => l.name == levelStr,
            orElse: () => _level,
          );
          _major = profile['major'] as String? ?? _major;
          final examStr = profile['target_exam_date'] as String?;
          if (examStr != null) {
            _targetExamDate = DateTime.tryParse(examStr) ?? _targetExamDate;
          }
          _streakDays = (profile['streak_days'] as num?)?.toInt() ?? _streakDays;
          _bestStreakDays =
              (profile['best_streak_days'] as num?)?.toInt() ?? _bestStreakDays;
          _lastStudyDateYmd = profile['last_study_date'] as String?;
          final cloudDates = (profile['study_dates'] as List?)?.cast<String>();
          if (cloudDates != null) {
            _studyDatesYmd
              ..clear()
              ..addAll(cloudDates);
          }
          if (_lastStudyDateYmd != null) {
            _studyDatesYmd.add(_lastStudyDateYmd!);
          }
          _drillsCompleted =
              (profile['drills_completed'] as num?)?.toInt() ?? _drillsCompleted;
          _onboardingCompleted = true;
          reconcileStreakForToday();
        }

        if (snapshot.sessions.isNotEmpty) {
          _sessions
            ..clear()
            ..addAll(
              snapshot.sessions.map(
                (row) => QuizSessionRecord(
                  id: row['client_session_id'] as String? ??
                      (row['id'] as String? ?? ''),
                  title: row['title'] as String? ?? 'Drill Session',
                  timestampIso: row['completed_at'] as String? ??
                      DateTime.now().toIso8601String(),
                  totalItems: (row['total_items'] as num?)?.toInt() ?? 0,
                  correctCount: (row['correct_count'] as num?)?.toInt() ?? 0,
                  scorePercent: (row['score_percent'] as num?)?.toInt() ?? 0,
                  isTimedExam: row['is_timed_exam'] as bool? ?? false,
                  subjectName: row['subject_name'] as String?,
                ),
              ),
            );
        }

        _bookmarkedIds.clear();
        _incorrectIds.clear();
        for (final row in snapshot.questionStates) {
          final qId = row['question_id'] as String?;
          if (qId == null) continue;
          if (row['is_bookmarked'] == true) _bookmarkedIds.add(qId);
          if (row['is_incorrect'] == true) _incorrectIds.add(qId);
        }

        _moduleProgress.clear();
        _savedModuleIds.clear();
        for (final row in snapshot.moduleProgress) {
          final mId = row['module_id'] as String?;
          if (mId == null) continue;
          _moduleProgress[mId] = (row['progress'] as num?)?.toDouble() ?? 0.0;
          if (row['is_saved'] == true) _savedModuleIds.add(mId);
        }

        await _saveToStorage();
      } else if (preferLocalIfCloudEmpty && _onboardingCompleted) {
        await _pushFullStateToCloud();
      }
    } catch (e) {
      _lastSyncError = e.toString();
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _pushFullStateToCloud() async {
    if (!_sync.isSignedIn) return;
    await _sync.upsertProfile(
      learnerName: _learnerName,
      level: _level,
      major: _major,
      targetExamDate: _targetExamDate,
      streakDays: _streakDays,
      bestStreakDays: _bestStreakDays,
      lastStudyDateYmd: _lastStudyDateYmd,
      studyDates: _studyDatesYmd.toList()..sort(),
      drillsCompleted: _drillsCompleted,
    );
    for (final s in _sessions.take(20)) {
      await _sync.upsertSession(s);
    }
    for (final entry in _moduleProgress.entries) {
      await _sync.upsertModuleProgress(
        moduleId: entry.key,
        progress: entry.value,
        isSaved: _savedModuleIds.contains(entry.key),
      );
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
        'bestStreakDays': _bestStreakDays,
        'lastStudyDateYmd': _lastStudyDateYmd,
        'studyDatesYmd': _studyDatesYmd.toList()..sort(),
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
      // Ignore storage errors in non-persistent environments
    }
  }

  void _touchDailyStreak() {
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final todayYmd = _formatYmd(today);
    _studyDatesYmd.add(todayYmd);

    if (_lastStudyDateYmd == todayYmd) {
      if (_streakDays == 0) _streakDays = 1;
      if (_streakDays > _bestStreakDays) _bestStreakDays = _streakDays;
      return;
    }

    final last = _parseYmd(_lastStudyDateYmd);
    if (last != null && today.difference(last).inDays == 1) {
      _streakDays++;
    } else {
      _streakDays = 1;
    }
    if (_streakDays > _bestStreakDays) {
      _bestStreakDays = _streakDays;
    }
    _lastStudyDateYmd = todayYmd;
  }

  void _syncProfileInBackground() {
    if (!_sync.isSignedIn) return;
    unawaited(
      _sync
          .upsertProfile(
            learnerName: _learnerName,
            level: _level,
            major: _major,
            targetExamDate: _targetExamDate,
            streakDays: _streakDays,
            bestStreakDays: _bestStreakDays,
            lastStudyDateYmd: _lastStudyDateYmd,
            studyDates: _studyDatesYmd.toList()..sort(),
            drillsCompleted: _drillsCompleted,
          )
          .catchError((_) {}),
    );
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
    _syncProfileInBackground();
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
    _syncProfileInBackground();
  }

  void toggleBookmark(String questionId) {
    if (_bookmarkedIds.contains(questionId)) {
      _bookmarkedIds.remove(questionId);
    } else {
      _bookmarkedIds.add(questionId);
    }
    notifyListeners();
    _saveToStorage();

    if (_sync.isSignedIn) {
      final q = LptContentBank.questions.firstWhere(
        (item) => item.id == questionId,
        orElse: () => LptContentBank.questions.first,
      );
      unawaited(
        _sync
            .upsertQuestionState(
              questionId: questionId,
              subject: q.subject,
              isBookmarked: _bookmarkedIds.contains(questionId),
              isIncorrect: _incorrectIds.contains(questionId),
            )
            .catchError((_) {}),
      );
    }
  }

  void updateModuleProgress(String moduleId, double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    _moduleProgress[moduleId] = clamped;
    if (clamped > 0) _touchDailyStreak();
    notifyListeners();
    _saveToStorage();

    if (_sync.isSignedIn) {
      _syncProfileInBackground();
      unawaited(
        _sync
            .upsertModuleProgress(
              moduleId: moduleId,
              progress: clamped,
              isSaved: _savedModuleIds.contains(moduleId),
            )
            .catchError((_) {}),
      );
    }
  }

  void toggleModuleSaved(String moduleId) {
    if (_savedModuleIds.contains(moduleId)) {
      _savedModuleIds.remove(moduleId);
    } else {
      _savedModuleIds.add(moduleId);
    }
    notifyListeners();
    _saveToStorage();

    if (_sync.isSignedIn) {
      unawaited(
        _sync
            .upsertModuleProgress(
              moduleId: moduleId,
              progress: _moduleProgress[moduleId] ?? 0.0,
              isSaved: _savedModuleIds.contains(moduleId),
            )
            .catchError((_) {}),
      );
    }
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

      if (_sync.isSignedIn) {
        unawaited(
          _sync
              .upsertQuestionState(
                questionId: q.id,
                subject: q.subject,
                isBookmarked: _bookmarkedIds.contains(q.id),
                isIncorrect: _incorrectIds.contains(q.id),
              )
              .catchError((_) {}),
        );
      }
    }

    final record = QuizSessionRecord(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      title: result.title,
      timestampIso: DateTime.now().toIso8601String(),
      totalItems: result.totalItems,
      correctCount: result.correctCount,
      scorePercent: result.scorePercent,
      isTimedExam: result.isTimedExam,
      subjectName: result.subject?.name,
    );

    _sessions.insert(0, record);
    notifyListeners();
    _saveToStorage();

    if (_sync.isSignedIn) {
      _syncProfileInBackground();
      unawaited(_sync.upsertSession(record).catchError((_) {}));
    }
  }

  Future<void> resetAllProgress({bool resetOnboarding = false}) async {
    _streakDays = 0;
    _bestStreakDays = 0;
    _lastStudyDateYmd = null;
    _studyDatesYmd.clear();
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

    if (_sync.isSignedIn) {
      unawaited(_sync.clearCloudProgress().catchError((_) {}));
      _syncProfileInBackground();
    }
  }
}
