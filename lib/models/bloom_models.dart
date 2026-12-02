enum LptLevel {
  elementary(
    'Elementary (BEEd)',
    'GenEd 40% • ProfEd 60%',
  ),
  secondary(
    'Secondary (BSEd)',
    'GenEd 20% • ProfEd 40% • Major 40%',
  );

  const LptLevel(this.label, this.weightSummary);
  final String label;
  final String weightSummary;

  List<LptSubject> get activeSubjects => this == LptLevel.elementary
      ? const [LptSubject.genEd, LptSubject.profEd]
      : const [LptSubject.genEd, LptSubject.profEd, LptSubject.specialization];

  double weightFor(LptSubject subject) {
    if (this == LptLevel.elementary) {
      return switch (subject) {
        LptSubject.genEd => 0.40,
        LptSubject.profEd => 0.60,
        LptSubject.specialization => 0.0,
      };
    }
    return switch (subject) {
      LptSubject.genEd => 0.20,
      LptSubject.profEd => 0.40,
      LptSubject.specialization => 0.40,
    };
  }
}

enum LptSubject {
  profEd('ProfEd', 'Professional Education (ProfEd)'),
  genEd('GenEd', 'General Education (GenEd)'),
  specialization('Specialization', 'Area of Specialization (Major)');

  const LptSubject(this.shortLabel, this.fullLabel);
  final String shortLabel;
  final String fullLabel;
}

/// Cognitive levels from Revised Bloom's Taxonomy used in the PRC Enhanced TOS.
enum BloomLevel {
  remember('Remember'),
  understand('Understand'),
  apply('Apply'),
  analyze('Analyze'),
  evaluate('Evaluate'),
  create('Create');

  const BloomLevel(this.label);
  final String label;
}

class LptQuestion {
  const LptQuestion({
    required this.id,
    required this.subject,
    required this.subCategory,
    required this.topic,
    required this.bloomLevel,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.rationale,
    this.majorTag,
  });

  final String id;
  final LptSubject subject;
  /// PRC TOS subject area or cluster (e.g. "Assessment of Learning", "Filipino", "English Major").
  final String subCategory;
  final String topic;
  final BloomLevel bloomLevel;
  final String prompt;
  final List<String> choices; // 4 choices: A, B, C, D
  final int correctIndex;
  final String rationale;
  /// Non-null when this question belongs to a specific Secondary Area of Specialization.
  final String? majorTag;

  String get correctChoiceText => choices[correctIndex];
}

class StudyModule {
  const StudyModule({
    required this.id,
    required this.subject,
    required this.subCategory,
    required this.moduleLabel,
    required this.title,
    required this.summary,
    required this.pages,
    required this.readMinutes,
    required this.iconName,
    required this.keyPoints,
    this.majorTag,
    this.progress = 0.0,
    this.isSaved = false,
  });

  final String id;
  final LptSubject subject;
  final String subCategory;
  final String moduleLabel;
  final String title;
  final String summary;
  final int pages;
  final int readMinutes;
  final String iconName;
  final List<String> keyPoints;
  final String? majorTag;
  final double progress; // 0.0 to 1.0
  final bool isSaved;

  bool get isCompleted => progress >= 1.0;

  String get statusLabel {
    if (isCompleted) return 'Completed';
    if (progress > 0) return '${(progress * 100).round()}% read';
    if (isSaved) return 'Saved';
    return '$readMinutes min read';
  }

  StudyModule copyWith({
    double? progress,
    bool? isSaved,
  }) {
    return StudyModule(
      id: id,
      subject: subject,
      subCategory: subCategory,
      moduleLabel: moduleLabel,
      title: title,
      summary: summary,
      pages: pages,
      readMinutes: readMinutes,
      iconName: iconName,
      keyPoints: keyPoints,
      majorTag: majorTag,
      progress: progress ?? this.progress,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

class QuizSessionRecord {
  const QuizSessionRecord({
    required this.id,
    required this.title,
    required this.timestampIso,
    required this.totalItems,
    required this.correctCount,
    required this.scorePercent,
    required this.isTimedExam,
    this.subjectName,
  });

  final String id;
  final String title;
  final String timestampIso;
  final int totalItems;
  final int correctCount;
  final int scorePercent;
  final bool isTimedExam;
  final String? subjectName;

  LptSubject? get subject {
    if (subjectName == null) return null;
    for (final s in LptSubject.values) {
      if (s.name == subjectName) return s;
    }
    return null;
  }

  String get dateLabel {
    final parsed = DateTime.tryParse(timestampIso);
    if (parsed == null) return '$totalItems items';
    final now = DateTime.now();
    final diff = now.difference(parsed);
    final String when;
    if (diff.inMinutes < 1) {
      when = 'Just now';
    } else if (diff.inHours < 24 && parsed.day == now.day) {
      when = 'Today';
    } else if (diff.inHours < 48) {
      when = 'Yesterday';
    } else {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      when = '${months[parsed.month - 1]} ${parsed.day}';
    }
    return '$when • $totalItems items';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'timestampIso': timestampIso,
        'totalItems': totalItems,
        'correctCount': correctCount,
        'scorePercent': scorePercent,
        'isTimedExam': isTimedExam,
        'subjectName': subjectName,
      };

  factory QuizSessionRecord.fromJson(Map<String, dynamic> json) {
    return QuizSessionRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Drill Session',
      timestampIso:
          json['timestampIso'] as String? ?? DateTime.now().toIso8601String(),
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
      isTimedExam: json['isTimedExam'] as bool? ?? false,
      subjectName: json['subjectName'] as String?,
    );
  }
}

class QuizAttemptResult {
  const QuizAttemptResult({
    required this.title,
    required this.subtitle,
    required this.questions,
    required this.selectedAnswers,
    required this.duration,
    required this.retakesRemaining,
    required this.isReviewLocked,
    required this.isTimedExam,
    this.subject,
  });

  final String title;
  final String subtitle;
  final List<LptQuestion> questions;
  final Map<String, int> selectedAnswers;
  final Duration duration;
  final int retakesRemaining;
  final bool isReviewLocked;
  final bool isTimedExam;
  final LptSubject? subject;

  int get totalItems => questions.length;

  int get correctCount {
    var count = 0;
    for (final q in questions) {
      if (selectedAnswers[q.id] == q.correctIndex) {
        count++;
      }
    }
    return count;
  }

  int get incorrectCount => totalItems - correctCount;

  int get scorePercent =>
      totalItems == 0 ? 0 : ((correctCount / totalItems) * 100).round();

  /// Official PRC LET passing average is 75%, with no subject below 50%.
  bool get passedBenchmark => scorePercent >= 75;
  bool get belowFloor => scorePercent < 50;

  String get formattedDuration {
    final mins = duration.inMinutes;
    final secs = duration.inSeconds % 60;
    if (mins == 0) return '${secs}s';
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }

  QuizAttemptResult copyWith({
    int? retakesRemaining,
    bool? isReviewLocked,
  }) {
    return QuizAttemptResult(
      title: title,
      subtitle: subtitle,
      questions: questions,
      selectedAnswers: selectedAnswers,
      duration: duration,
      retakesRemaining: retakesRemaining ?? this.retakesRemaining,
      isReviewLocked: isReviewLocked ?? this.isReviewLocked,
      isTimedExam: isTimedExam,
      subject: subject,
    );
  }
}
