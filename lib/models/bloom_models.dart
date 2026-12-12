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
  profEd('ProfEd', 'Professional Education'),
  genEd('GenEd', 'General Education'),
  specialization('Specialization', 'Area of Specialization');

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

  QuestionDifficulty get defaultDifficulty => switch (this) {
        BloomLevel.remember || BloomLevel.understand => QuestionDifficulty.easy,
        BloomLevel.apply => QuestionDifficulty.moderate,
        BloomLevel.analyze ||
        BloomLevel.evaluate ||
        BloomLevel.create =>
          QuestionDifficulty.difficult,
      };
}

enum QuestionDifficulty {
  easy('Easy'),
  moderate('Moderate'),
  difficult('Difficult');

  const QuestionDifficulty(this.label);
  final String label;
}

enum QuestionReviewStatus {
  draft,
  inReview,
  published,
  archived,
}

enum QuizMode {
  practice('Practice Mode'),
  timedDrill('Timed Drill'),
  mockExam('Mock Examination');

  const QuizMode(this.label);
  final String label;

  bool get isTimed => this == QuizMode.timedDrill || this == QuizMode.mockExam;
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
    this.pathwayIds,
    this.examLevel,
    this.blueprintVersion,
    this.curriculumVersion,
    this.difficultyOverride,
    this.tosCompetencyOverride,
    this.source = 'Daisies&Drills Editorial Bank (PRC Enhanced TOS)',
    this.reviewStatus = QuestionReviewStatus.published,
  });

  final String id;
  final LptSubject subject;
  final String subCategory;
  final String topic;
  final BloomLevel bloomLevel;
  final String prompt;
  final List<String> choices; // 4 choices: A, B, C, D
  final int correctIndex;
  final String rationale;
  final String? majorTag;
  final List<String>? pathwayIds;
  final String? examLevel; // 'elementary', 'secondary', or 'shared'
  final String? blueprintVersion; // e.g. 'PRC-2053A-2025' once validated
  final String? curriculumVersion; // 'current', 'old', or null
  final QuestionDifficulty? difficultyOverride;
  final String? tosCompetencyOverride;
  final String source;
  final QuestionReviewStatus reviewStatus;

  QuestionDifficulty get difficulty =>
      difficultyOverride ?? bloomLevel.defaultDifficulty;

  String get tosCompetency =>
      tosCompetencyOverride ?? 'PRC TOS • $subCategory — $topic';

  String get correctChoiceText => choices[correctIndex];

  factory LptQuestion.fromCmsJson(Map<String, dynamic> json) {
    final subject = LptSubject.values.firstWhere(
      (s) => s.name == json['subject_name'],
      orElse: () => LptSubject.profEd,
    );
    final bloom = BloomLevel.values.firstWhere(
      (b) => b.name == json['bloom_level'],
      orElse: () => BloomLevel.apply,
    );
    final diff = QuestionDifficulty.values.firstWhere(
      (d) => d.name == json['difficulty'],
      orElse: () => bloom.defaultDifficulty,
    );
    final statusStr = json['review_status'] as String? ?? 'published';
    final status = switch (statusStr) {
      'draft' => QuestionReviewStatus.draft,
      'in_review' => QuestionReviewStatus.inReview,
      'archived' => QuestionReviewStatus.archived,
      _ => QuestionReviewStatus.published,
    };
    final rawChoices = (json['choices'] as List?)?.cast<String>() ?? const [];
    return LptQuestion(
      id: json['id'] as String,
      subject: subject,
      subCategory: json['sub_category'] as String? ?? subject.shortLabel,
      majorTag: json['major_tag'] as String?,
      pathwayIds: (json['pathway_id'] as List?)?.cast<String>(),
      examLevel: json['exam_level'] as String?,
      blueprintVersion: json['blueprint_version'] as String?,
      curriculumVersion: json['curriculum_version'] as String?,
      topic: json['topic'] as String? ?? 'General',
      bloomLevel: bloom,
      difficultyOverride: diff,
      tosCompetencyOverride:
          (json['tos_competency'] as String?)?.isNotEmpty == true
              ? json['tos_competency'] as String
              : null,
      source: json['source_author'] as String? ?? 'Daisies&Drills CMS',
      reviewStatus: status,
      prompt: json['prompt'] as String? ?? '',
      choices: rawChoices.length == 4
          ? rawChoices
          : const ['Option A', 'Option B', 'Option C', 'Option D'],
      correctIndex: ((json['correct_index'] as num?)?.toInt() ?? 0).clamp(0, 3),
      rationale: json['rationale'] as String? ?? '',
    );
  }

  Map<String, dynamic> toCmsJson() => {
        'id': id,
        'subject_name': subject.name,
        'sub_category': subCategory,
        'major_tag': majorTag,
        'pathway_id': pathwayIds,
        'exam_level': examLevel,
        'blueprint_version': blueprintVersion,
        'curriculum_version': curriculumVersion,
        'topic': topic,
        'bloom_level': bloomLevel.name,
        'difficulty': difficulty.name,
        'tos_competency': tosCompetencyOverride,
        'source_author': source,
        'review_status': switch (reviewStatus) {
          QuestionReviewStatus.draft => 'draft',
          QuestionReviewStatus.inReview => 'in_review',
          QuestionReviewStatus.archived => 'archived',
          QuestionReviewStatus.published => 'published',
        },
        'prompt': prompt,
        'choices': choices,
        'correct_index': correctIndex,
        'rationale': rationale,
      };
}

/// Side-by-side contrast row for high-confusion LET concepts (e.g., Tyler vs. Taba).
class StudyComparisonRow {
  const StudyComparisonRow({
    required this.leftLabel,
    required this.rightLabel,
    required this.keyDifference,
  });

  final String leftLabel;
  final String rightLabel;
  final String keyDifference;
}

/// Active-recall tap-to-flip flashcard embedded inside a StudyModule lesson.
class StudyFlashcard {
  const StudyFlashcard({
    required this.front,
    required this.back,
  });

  final String front;
  final String back;
}

/// Inline "Check Your Understanding" question embedded inside a StudyModule lesson.
class StudyQuickCheck {
  const StudyQuickCheck({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.rationale,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String rationale;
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
    this.classroomScenario,
    this.comparisons = const [],
    this.mnemonicTitle,
    this.mnemonicBody,
    this.examTrap,
    this.flashcards = const [],
    this.quickChecks = const [],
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
  final String? classroomScenario;
  final List<StudyComparisonRow> comparisons;
  final String? mnemonicTitle;
  final String? mnemonicBody;
  final String? examTrap;
  final List<StudyFlashcard> flashcards;
  final List<StudyQuickCheck> quickChecks;
  final String? majorTag;
  final double progress; // 0.0 to 1.0
  final bool isSaved;

  bool get isCompleted => progress >= 1.0;

  String get statusLabel {
    if (isCompleted) return 'Completed';
    if (progress > 0) return '${(progress * 100).round()}% read';
    if (isSaved) return 'Saved';
    return '$readMinutes min lesson';
  }

  /// Honest summary of interactive learning elements inside this lesson.
  String get lessonMetaLabel {
    final parts = <String>['$readMinutes min'];
    if (flashcards.isNotEmpty) parts.add('${flashcards.length} flashcards');
    if (quickChecks.isNotEmpty) parts.add('${quickChecks.length} checks');
    return parts.join(' • ');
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
      classroomScenario: classroomScenario,
      comparisons: comparisons,
      mnemonicTitle: mnemonicTitle,
      mnemonicBody: mnemonicBody,
      examTrap: examTrap,
      flashcards: flashcards,
      quickChecks: quickChecks,
      majorTag: majorTag,
      progress: progress ?? this.progress,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

class QuizAttemptStats {
  const QuizAttemptStats({
    required this.quizKey,
    required this.firstScore,
    required this.latestScore,
    required this.bestScore,
    required this.attemptCount,
  });

  final String quizKey;
  final int firstScore;
  final int latestScore;
  final int bestScore;
  final int attemptCount;

  QuizAttemptStats recordNext(int scorePercent) {
    return QuizAttemptStats(
      quizKey: quizKey,
      firstScore: firstScore,
      latestScore: scorePercent,
      bestScore: scorePercent > bestScore ? scorePercent : bestScore,
      attemptCount: attemptCount + 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'quizKey': quizKey,
        'firstScore': firstScore,
        'latestScore': latestScore,
        'bestScore': bestScore,
        'attemptCount': attemptCount,
      };

  factory QuizAttemptStats.fromJson(Map<String, dynamic> json) {
    return QuizAttemptStats(
      quizKey: json['quizKey'] as String? ?? '',
      firstScore: (json['firstScore'] as num?)?.toInt() ?? 0,
      latestScore: (json['latestScore'] as num?)?.toInt() ?? 0,
      bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
      attemptCount: (json['attemptCount'] as num?)?.toInt() ?? 1,
    );
  }
}

class InProgressQuizDraft {
  const InProgressQuizDraft({
    required this.quizKey,
    required this.title,
    required this.subtitle,
    required this.mode,
    required this.questionIds,
    required this.selectedAnswers,
    required this.currentIndex,
    required this.remainingSeconds,
    this.subjectName,
  });

  final String quizKey;
  final String title;
  final String subtitle;
  final QuizMode mode;
  final List<String> questionIds;
  final Map<String, int> selectedAnswers;
  final int currentIndex;
  final int remainingSeconds;
  final String? subjectName;

  int get answeredCount => selectedAnswers.length;
  int get totalItems => questionIds.length;

  LptSubject? get subject {
    if (subjectName == null) return null;
    for (final s in LptSubject.values) {
      if (s.name == subjectName) return s;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'quizKey': quizKey,
        'title': title,
        'subtitle': subtitle,
        'mode': mode.name,
        'questionIds': questionIds,
        'selectedAnswers': selectedAnswers,
        'currentIndex': currentIndex,
        'remainingSeconds': remainingSeconds,
        'subjectName': subjectName,
      };

  factory InProgressQuizDraft.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'] as String?;
    final mode = QuizMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => QuizMode.practice,
    );
    final rawAnswers = (json['selectedAnswers'] as Map?) ?? {};
    return InProgressQuizDraft(
      quizKey: json['quizKey'] as String? ?? 'draft',
      title: json['title'] as String? ?? 'Unfinished Drill',
      subtitle: json['subtitle'] as String? ?? '',
      mode: mode,
      questionIds: ((json['questionIds'] as List?) ?? []).cast<String>(),
      selectedAnswers: {
        for (final e in rawAnswers.entries)
          e.key.toString(): (e.value as num).toInt(),
      },
      currentIndex: (json['currentIndex'] as num?)?.toInt() ?? 0,
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt() ?? 0,
      subjectName: json['subjectName'] as String?,
    );
  }
}

enum RecommendationType {
  reviewMistakes,
  spacedRepetition,
  unfinishedModule,
  neglectedSubject,
  quickStarter,
}

class StudyRecommendation {
  const StudyRecommendation({
    required this.type,
    required this.title,
    required this.reason,
    required this.actionLabel,
    required this.estimatedMinutes,
    this.moduleId,
    this.subject,
  });

  final RecommendationType type;
  final String title;
  final String reason;
  final String actionLabel;
  final int estimatedMinutes;
  final String? moduleId;
  final LptSubject? subject;
}

class QuizSessionRecord {
  const QuizSessionRecord({
    required this.id,
    required this.quizKey,
    required this.title,
    required this.timestampIso,
    required this.totalItems,
    required this.correctCount,
    required this.scorePercent,
    required this.mode,
    this.subjectName,
  });

  final String id;
  final String quizKey;
  final String title;
  final String timestampIso;
  final int totalItems;
  final int correctCount;
  final int scorePercent;
  final QuizMode mode;
  final String? subjectName;

  bool get isTimedExam => mode.isTimed;

  LptSubject? get subject {
    if (subjectName == null) return null;
    for (final s in LptSubject.values) {
      if (s.name == subjectName) return s;
    }
    return null;
  }

  String get dateLabel {
    final parsed = DateTime.tryParse(timestampIso)?.toLocal();
    if (parsed == null) return '$totalItems items';
    final now = DateTime.now();
    final diff = now.difference(parsed);
    final today = DateTime(now.year, now.month, now.day);
    final sessionDay = DateTime(parsed.year, parsed.month, parsed.day);
    final dayDiff = today.difference(sessionDay).inDays;
    final String when;
    if (diff.inMinutes < 1 && !diff.isNegative) {
      when = 'Just now';
    } else if (dayDiff == 0) {
      when = 'Today';
    } else if (dayDiff == 1) {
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
        'quizKey': quizKey,
        'title': title,
        'timestampIso': timestampIso,
        'totalItems': totalItems,
        'correctCount': correctCount,
        'scorePercent': scorePercent,
        'mode': mode.name,
        'isTimedExam': mode.isTimed,
        'subjectName': subjectName,
      };

  factory QuizSessionRecord.fromJson(Map<String, dynamic> json) {
    final modeStr = json['mode'] as String?;
    final QuizMode mode;
    if (modeStr != null) {
      mode = QuizMode.values.firstWhere(
        (m) => m.name == modeStr,
        orElse: () => QuizMode.practice,
      );
    } else {
      mode = (json['isTimedExam'] as bool? ?? false)
          ? QuizMode.mockExam
          : QuizMode.practice;
    }

    return QuizSessionRecord(
      id: json['id'] as String? ?? '',
      quizKey: json['quizKey'] as String? ?? (json['title'] as String? ?? 'drill'),
      title: json['title'] as String? ?? 'Drill Session',
      timestampIso:
          json['timestampIso'] as String? ?? DateTime.now().toIso8601String(),
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
      mode: mode,
      subjectName: json['subjectName'] as String?,
    );
  }
}

class QuizAttemptResult {
  const QuizAttemptResult({
    required this.quizKey,
    required this.title,
    required this.subtitle,
    required this.mode,
    required this.questions,
    required this.selectedAnswers,
    required this.duration,
    this.subject,
    this.attemptStats,
  });

  final String quizKey;
  final String title;
  final String subtitle;
  final QuizMode mode;
  final List<LptQuestion> questions;
  final Map<String, int> selectedAnswers;
  final Duration duration;
  final LptSubject? subject;
  final QuizAttemptStats? attemptStats;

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

  bool get meetsPracticeTarget => scorePercent >= 75;
  bool get belowFiftyPercent => scorePercent < 50;

  String get formattedDuration {
    final mins = duration.inMinutes;
    final secs = duration.inSeconds % 60;
    if (mins == 0) return '${secs}s';
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }
}

/// A learner-shared quiz/exam result post displayed in the Profile Activity feed.
class ProfileActivityPost {
  const ProfileActivityPost({
    required this.id,
    required this.quizTitle,
    required this.subtitle,
    required this.scorePercent,
    required this.correctCount,
    required this.totalItems,
    required this.isTimedExam,
    required this.createdAtIso,
    this.caption = '',
  });

  final String id;
  final String quizTitle;
  final String subtitle;
  final int scorePercent;
  final int correctCount;
  final int totalItems;
  final bool isTimedExam;
  final String createdAtIso;
  final String caption;

  String get relativeTimeLabel {
    final dt = DateTime.tryParse(createdAtIso)?.toLocal();
    if (dt == null) return 'Recently';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'quizTitle': quizTitle,
        'subtitle': subtitle,
        'scorePercent': scorePercent,
        'correctCount': correctCount,
        'totalItems': totalItems,
        'isTimedExam': isTimedExam,
        'createdAtIso': createdAtIso,
        'caption': caption,
      };

  factory ProfileActivityPost.fromJson(Map<String, dynamic> json) {
    return ProfileActivityPost(
      id: json['id'] as String? ?? '',
      quizTitle: json['quizTitle'] as String? ?? 'Practice Drill',
      subtitle: json['subtitle'] as String? ?? '',
      scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      isTimedExam: json['isTimedExam'] as bool? ?? false,
      createdAtIso:
          json['createdAtIso'] as String? ?? DateTime.now().toIso8601String(),
      caption: json['caption'] as String? ?? '',
    );
  }
}

/// Per-component accuracy slice for the 5-question Initial Diagnostic Assessment.
class DiagnosticComponentScore {
  const DiagnosticComponentScore({
    required this.label,
    required this.correct,
    required this.total,
  });

  final String label;
  final int correct;
  final int total;

  Map<String, dynamic> toJson() => {
        'label': label,
        'correct': correct,
        'total': total,
      };

  factory DiagnosticComponentScore.fromJson(Map<String, dynamic> json) {
    return DiagnosticComponentScore(
      label: json['label'] as String? ?? '',
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Offline-first persisted record of the user's Stage 4 Initial Diagnostic Assessment.
/// Intentionally stores raw quiz accuracy & missed topics only — never fabricates
/// topic mastery or LET exam readiness from a 5-question sample.
class DiagnosticAssessmentRecord {
  const DiagnosticAssessmentRecord({
    required this.pathwayId,
    required this.pathwayTitle,
    required this.questionIds,
    required this.selectedAnswers,
    required this.missedQuestionIds,
    required this.missedTopics,
    required this.componentBreakdown,
    required this.correctCount,
    required this.totalItems,
    required this.completedAtIso,
  });

  final String pathwayId;
  final String pathwayTitle;
  final List<String> questionIds;
  final Map<String, int> selectedAnswers;
  final List<String> missedQuestionIds;
  final List<String> missedTopics;
  final List<DiagnosticComponentScore> componentBreakdown;
  final int correctCount;
  final int totalItems;
  final String completedAtIso;

  Map<String, dynamic> toJson() => {
        'pathwayId': pathwayId,
        'pathwayTitle': pathwayTitle,
        'questionIds': questionIds,
        'selectedAnswers': selectedAnswers,
        'missedQuestionIds': missedQuestionIds,
        'missedTopics': missedTopics,
        'componentBreakdown':
            componentBreakdown.map((c) => c.toJson()).toList(),
        'correctCount': correctCount,
        'totalItems': totalItems,
        'completedAtIso': completedAtIso,
      };

  factory DiagnosticAssessmentRecord.fromJson(Map<String, dynamic> json) {
    final rawSelected = json['selectedAnswers'] as Map? ?? const {};
    final rawComponents = (json['componentBreakdown'] as List?) ?? const [];
    return DiagnosticAssessmentRecord(
      pathwayId: json['pathwayId'] as String? ?? 'core_foundation',
      pathwayTitle: json['pathwayTitle'] as String? ?? 'Core LET Foundation',
      questionIds: ((json['questionIds'] as List?) ?? const []).cast<String>(),
      selectedAnswers: {
        for (final e in rawSelected.entries)
          e.key.toString(): (e.value as num).toInt(),
      },
      missedQuestionIds:
          ((json['missedQuestionIds'] as List?) ?? const []).cast<String>(),
      missedTopics:
          ((json['missedTopics'] as List?) ?? const []).cast<String>(),
      componentBreakdown: rawComponents
          .whereType<Map>()
          .map(
            (m) => DiagnosticComponentScore.fromJson(
              Map<String, dynamic>.from(m),
            ),
          )
          .toList(growable: false),
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 5,
      completedAtIso:
          json['completedAtIso'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}
