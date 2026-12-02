import 'package:flutter/foundation.dart';
import '../data/sample_lpt_data.dart';
import '../models/bloom_models.dart';

class BloomAppState extends ChangeNotifier {
  BloomAppState()
      : _modules = List<StudyModule>.from(SampleLptData.modules),
        _sessions = List<QuizSessionRecord>.from(SampleLptData.initialSessions),
        _bookmarkedIds = {'q1', 'q2', 'q5', 'q10'},
        _incorrectIds = {'q2', 'q7', 'q11'};

  final List<StudyModule> _modules;
  final List<QuizSessionRecord> _sessions;
  final Set<String> _bookmarkedIds;
  final Set<String> _incorrectIds;

  String _learnerName = 'Future Teacher';
  String _specializationTrack = 'Secondary • Professional Education';
  DateTime _targetExamDate = DateTime.now().add(const Duration(days: 18));
  int _streakDays = 6;
  int _drillsCompleted = 370;
  final int _weeklyDrillGoal = 500;
  int _avgMockScore = 82;

  final Map<LptSubject, int> _subjectMastery = {
    LptSubject.profEd: 79,
    LptSubject.genEd: 72,
    LptSubject.specialization: 68,
  };

  List<StudyModule> get modules => List.unmodifiable(_modules);
  List<LptQuestion> get allQuestions => SampleLptData.questions;
  List<QuizSessionRecord> get recentSessions => List.unmodifiable(_sessions);

  String get learnerName => _learnerName;
  String get specializationTrack => _specializationTrack;
  DateTime get targetExamDate => _targetExamDate;
  int get streakDays => _streakDays;
  int get drillsCompleted => _drillsCompleted;
  int get weeklyDrillGoal => _weeklyDrillGoal;
  int get avgMockScore => _avgMockScore;

  int get daysUntilExam {
    final diff = _targetExamDate.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  int get overallReadiness {
    final values = _subjectMastery.values;
    if (values.isEmpty) return 0;
    return (values.reduce((a, b) => a + b) / values.length).round();
  }

  int masteryFor(LptSubject subject) => _subjectMastery[subject] ?? 0;

  LptSubject get weakestSubject {
    return _subjectMastery.entries
        .reduce((a, b) => a.value <= b.value ? a : b)
        .key;
  }

  StudyModule get continueReadingModule {
    return _modules.firstWhere(
      (m) => m.progress > 0 && !m.isCompleted,
      orElse: () => _modules.first,
    );
  }

  int get bookmarkedCount => _bookmarkedIds.length;
  int get incorrectCount => _incorrectIds.length;

  bool isBookmarked(String questionId) => _bookmarkedIds.contains(questionId);

  List<LptQuestion> get bookmarkedQuestions =>
      allQuestions.where((q) => _bookmarkedIds.contains(q.id)).toList();

  List<LptQuestion> get incorrectQuestions =>
      allQuestions.where((q) => _incorrectIds.contains(q.id)).toList();

  List<LptQuestion> questionsForSubject(LptSubject? subject) {
    if (subject == null) return List<LptQuestion>.from(allQuestions);
    return allQuestions.where((q) => q.subject == subject).toList();
  }

  void toggleBookmark(String questionId) {
    if (_bookmarkedIds.contains(questionId)) {
      _bookmarkedIds.remove(questionId);
    } else {
      _bookmarkedIds.add(questionId);
    }
    notifyListeners();
  }

  void updateModuleProgress(String moduleId, double progress) {
    final index = _modules.indexWhere((m) => m.id == moduleId);
    if (index == -1) return;
    _modules[index] = _modules[index].copyWith(
      progress: progress.clamp(0.0, 1.0),
    );
    notifyListeners();
  }

  void toggleModuleSaved(String moduleId) {
    final index = _modules.indexWhere((m) => m.id == moduleId);
    if (index == -1) return;
    _modules[index] = _modules[index].copyWith(isSaved: !_modules[index].isSaved);
    notifyListeners();
  }

  void recordQuizResult(QuizAttemptResult result) {
    _drillsCompleted += result.totalItems;

    for (final q in result.questions) {
      final selected = result.selectedAnswers[q.id];
      if (selected == q.correctIndex) {
        _incorrectIds.remove(q.id);
      } else {
        _incorrectIds.add(q.id);
      }
    }

    // Update subject mastery gently toward latest performance
    if (result.subject != null) {
      final current = _subjectMastery[result.subject!] ?? 70;
      _subjectMastery[result.subject!] =
          ((current * 0.7) + (result.scorePercent * 0.3)).round().clamp(0, 100);
    } else {
      _avgMockScore =
          ((_avgMockScore * 0.7) + (result.scorePercent * 0.3)).round();
    }

    _sessions.insert(
      0,
      QuizSessionRecord(
        id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
        title: result.title,
        dateLabel: 'Just now • ${result.totalItems} items',
        totalItems: result.totalItems,
        scorePercent: result.scorePercent,
        subject: result.subject,
      ),
    );
    notifyListeners();
  }

  void updateProfile({
    String? learnerName,
    String? specializationTrack,
    DateTime? targetExamDate,
  }) {
    if (learnerName != null && learnerName.trim().isNotEmpty) {
      _learnerName = learnerName.trim();
    }
    if (specializationTrack != null) {
      _specializationTrack = specializationTrack;
    }
    if (targetExamDate != null) {
      _targetExamDate = targetExamDate;
    }
    notifyListeners();
  }

  void incrementStreak() {
    _streakDays++;
    notifyListeners();
  }
}
