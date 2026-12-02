enum LptSubject {
  profEd('ProfEd', 'Professional Education (ProfEd)'),
  genEd('GenEd', 'General Education (GenEd)'),
  specialization('Specialization', 'Specialization');

  const LptSubject(this.shortLabel, this.fullLabel);
  final String shortLabel;
  final String fullLabel;
}

class LptQuestion {
  const LptQuestion({
    required this.id,
    required this.subject,
    required this.topic,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.rationale,
  });

  final String id;
  final LptSubject subject;
  final String topic;
  final String prompt;
  final List<String> choices; // Always 4 choices: A, B, C, D
  final int correctIndex;
  final String rationale;

  String get correctChoiceText => choices[correctIndex];
}

class StudyModule {
  const StudyModule({
    required this.id,
    required this.subject,
    required this.moduleLabel,
    required this.title,
    required this.summary,
    required this.pages,
    required this.readMinutes,
    required this.progress, // 0.0 to 1.0
    required this.isSaved,
    required this.iconName,
    required this.keyPoints,
  });

  final String id;
  final LptSubject subject;
  final String moduleLabel;
  final String title;
  final String summary;
  final int pages;
  final int readMinutes;
  final double progress;
  final bool isSaved;
  final String iconName;
  final List<String> keyPoints;

  bool get isCompleted => progress >= 1.0;

  String get statusLabel {
    if (isCompleted) return 'Completed';
    if (isSaved && progress == 0) return 'Saved';
    if (progress > 0) return '${(progress * 100).round()}% read';
    return '$readMinutes min read';
  }

  StudyModule copyWith({
    double? progress,
    bool? isSaved,
  }) {
    return StudyModule(
      id: id,
      subject: subject,
      moduleLabel: moduleLabel,
      title: title,
      summary: summary,
      pages: pages,
      readMinutes: readMinutes,
      progress: progress ?? this.progress,
      isSaved: isSaved ?? this.isSaved,
      iconName: iconName,
      keyPoints: keyPoints,
    );
  }
}

class QuizSessionRecord {
  const QuizSessionRecord({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.totalItems,
    required this.scorePercent,
    required this.subject,
  });

  final String id;
  final String title;
  final String dateLabel;
  final int totalItems;
  final int scorePercent;
  final LptSubject? subject;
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

  bool get passedBenchmark => scorePercent >= 75;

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
