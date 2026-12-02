import '../models/bloom_models.dart';

/// Exam-countdown study phases driven by `daysUntilExam`.
enum ExamStudyPhase {
  foundation, // > 45 days or no target date set
  reinforcement, // 15 - 45 days left
  finalCrunch; // < 15 days left

  String get label {
    switch (this) {
      case ExamStudyPhase.foundation:
        return 'Foundation Phase';
      case ExamStudyPhase.reinforcement:
        return 'Reinforcement Phase';
      case ExamStudyPhase.finalCrunch:
        return 'Final Crunch';
    }
  }
}

/// Per-question SM-2 / Leitner spaced-repetition memory record.
class QuestionMemoryState {
  const QuestionMemoryState({
    required this.questionId,
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easeFactor = 2.5,
    this.lapses = 0,
    this.lastAttemptIso,
    this.nextReviewIso,
  });

  final String questionId;
  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final int lapses;
  final String? lastAttemptIso;
  final String? nextReviewIso;

  bool isDue(DateTime now) {
    if (nextReviewIso == null) return false;
    final due = DateTime.tryParse(nextReviewIso!);
    return due != null && !due.isAfter(now);
  }

  int overdueDays(DateTime now) {
    if (nextReviewIso == null) return 0;
    final due = DateTime.tryParse(nextReviewIso!);
    if (due == null || due.isAfter(now)) return 0;
    return now.difference(due).inDays;
  }

  /// Updates SM-2 spaced repetition intervals after a learner answers a question.
  /// - Wrong answer: resets repetitions to 0, increments lapses, schedules in 1 day.
  /// - Right answer: expands interval (1d -> 3d -> 7d -> 14d -> 30d+) tuned by
  ///   easeFactor and the learner's survey confidence level.
  QuestionMemoryState recordReview({
    required bool isCorrect,
    required DateTime now,
    required String confidenceLevel,
  }) {
    if (!isCorrect) {
      final nextEase = (easeFactor - 0.25).clamp(1.3, 2.8);
      final nextDue = now.add(const Duration(days: 1));
      return QuestionMemoryState(
        questionId: questionId,
        repetitions: 0,
        intervalDays: 1,
        easeFactor: nextEase,
        lapses: lapses + 1,
        lastAttemptIso: now.toIso8601String(),
        nextReviewIso: nextDue.toIso8601String(),
      );
    }

    final nextReps = repetitions + 1;
    final nextEase = (easeFactor + 0.1).clamp(1.3, 2.8);
    final confidenceMultiplier = confidenceLevel == 'starter'
        ? 0.8
        : (confidenceLevel == 'boardReady' ? 1.15 : 1.0);

    int nextInterval;
    if (nextReps == 1) {
      nextInterval = confidenceLevel == 'starter' ? 1 : 2;
    } else if (nextReps == 2) {
      nextInterval = confidenceLevel == 'starter' ? 3 : 4;
    } else {
      final base = intervalDays < 3 ? 3 : intervalDays;
      nextInterval = (base * nextEase * confidenceMultiplier).round().clamp(4, 30);
    }

    final nextDue = now.add(Duration(days: nextInterval));
    return QuestionMemoryState(
      questionId: questionId,
      repetitions: nextReps,
      intervalDays: nextInterval,
      easeFactor: nextEase,
      lapses: lapses,
      lastAttemptIso: now.toIso8601String(),
      nextReviewIso: nextDue.toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'repetitions': repetitions,
        'intervalDays': intervalDays,
        'easeFactor': easeFactor,
        'lapses': lapses,
        'lastAttemptIso': lastAttemptIso,
        'nextReviewIso': nextReviewIso,
      };

  factory QuestionMemoryState.fromJson(Map<String, dynamic> json) =>
      QuestionMemoryState(
        questionId: json['questionId'] as String? ?? '',
        repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
        intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 0,
        easeFactor: (json['easeFactor'] as num?)?.toDouble() ?? 2.5,
        lapses: (json['lapses'] as num?)?.toInt() ?? 0,
        lastAttemptIso: json['lastAttemptIso'] as String?,
        nextReviewIso: json['nextReviewIso'] as String?,
      );
}

/// Smart LPT Adaptive Study Algorithm (offline-first, deterministic, zero-cost).
///
/// Five core pillars:
/// 1. SM-2 Spaced Repetition (`QuestionMemoryState`)
/// 2. PRC Exam-Impact Priority Scoring (`prioritizeSubjects`)
/// 3. 40 / 40 / 20 Adaptive Drill Mixer (`buildAdaptiveDrill`)
/// 4. Bloom's Taxonomy Difficulty Ramp (Recall -> HOTS as mastery >= 75%)
/// 5. Exam-Countdown Phase Shifting (`resolveStudyPhase`)
abstract final class LptStudyAlgorithm {
  /// Pillar 5: Determine study phase from days remaining until target PRC LET.
  static ExamStudyPhase resolveStudyPhase(int? daysUntilExam) {
    if (daysUntilExam == null || daysUntilExam > 45) {
      return ExamStudyPhase.foundation;
    }
    if (daysUntilExam >= 15) {
      return ExamStudyPhase.reinforcement;
    }
    return ExamStudyPhase.finalCrunch;
  }

  /// Pillar 2: Compute PRC Exam-Impact Priority score for a subject.
  /// Higher score = needs attention sooner.
  static double subjectPriorityScore({
    required LptLevel level,
    required LptSubject subject,
    required int? masteryPercent,
    required int attempts,
    required LptSubject? surveyPreferredSubject,
    required int daysSinceLastPracticed,
  }) {
    final prcWeight = level.weightFor(subject); // 0.20, 0.40, or 0.60
    final accuracyGap = masteryPercent == null
        ? 0.65 // Untested subject has moderate-high discovery priority
        : ((100 - masteryPercent) / 100.0).clamp(0.05, 1.0);

    // PRC 50% Floor Rule boost: failing any component fails the LET
    final floorRuleBoost =
        (masteryPercent != null && attempts >= 3 && masteryPercent < 50)
            ? 1.65
            : 1.0;

    // Gentle recency decay (1.0 today -> up to 1.5 after 7+ days untouched)
    final recencyDecay =
        1.0 + (daysSinceLastPracticed.clamp(0, 10) * 0.05);

    // Survey preference nudge
    final surveyBoost = surveyPreferredSubject == subject ? 1.25 : 1.0;

    return prcWeight *
        accuracyGap *
        floorRuleBoost *
        recencyDecay *
        surveyBoost;
  }

  /// Returns active subjects sorted from highest exam-impact priority to lowest.
  static List<LptSubject> rankSubjectsByPriority({
    required LptLevel level,
    required List<LptSubject> activeSubjects,
    required int? Function(LptSubject) masteryFor,
    required int Function(LptSubject) attemptsFor,
    required LptSubject? surveyPreferredSubject,
    required int Function(LptSubject) daysSinceLastPracticed,
  }) {
    final ranked = List<LptSubject>.from(activeSubjects);
    ranked.sort((a, b) {
      final scoreA = subjectPriorityScore(
        level: level,
        subject: a,
        masteryPercent: masteryFor(a),
        attempts: attemptsFor(a),
        surveyPreferredSubject: surveyPreferredSubject,
        daysSinceLastPracticed: daysSinceLastPracticed(a),
      );
      final scoreB = subjectPriorityScore(
        level: level,
        subject: b,
        masteryPercent: masteryFor(b),
        attempts: attemptsFor(b),
        surveyPreferredSubject: surveyPreferredSubject,
        daysSinceLastPracticed: daysSinceLastPracticed(b),
      );
      return scoreB.compareTo(scoreA);
    });
    return ranked;
  }

  /// Pillar 3 & 4: Build an adaptive drill using the 40 / 40 / 20 Mix Formula
  /// + Bloom's Taxonomy Difficulty Ramp.
  ///
  /// - 40% Overdue SM-2 / previously missed items (most lapses & overdue first)
  /// - 40% Unseen & weakest-subject items (difficulty ramped by mastery & confidence)
  /// - 20% Mastered reinforcement items for retention & confidence
  static List<LptQuestion> buildAdaptiveDrill({
    required List<LptQuestion> pool,
    required int count,
    required DateTime now,
    required Map<String, QuestionMemoryState> memoryStates,
    required Set<String> incorrectIds,
    required int? Function(LptSubject) masteryFor,
    required String confidenceLevel,
  }) {
    if (pool.isEmpty || count <= 0) return const [];
    final targetCount = count.clamp(1, pool.length);

    final dueOrMissed = <LptQuestion>[];
    final unseen = <LptQuestion>[];
    final mastered = <LptQuestion>[];

    for (final q in pool) {
      final mem = memoryStates[q.id];
      final isMissed = incorrectIds.contains(q.id);
      final isDue = mem != null && mem.isDue(now);
      if (isMissed || isDue) {
        dueOrMissed.add(q);
      } else if (mem == null) {
        unseen.add(q);
      } else {
        mastered.add(q);
      }
    }

    // Sort Bucket 1 (Due / Missed): highest lapses, then most overdue
    dueOrMissed.sort((a, b) {
      final memA = memoryStates[a.id];
      final memB = memoryStates[b.id];
      final lapsesCmp = (memB?.lapses ?? 0).compareTo(memA?.lapses ?? 0);
      if (lapsesCmp != 0) return lapsesCmp;
      return (memB?.overdueDays(now) ?? 0)
          .compareTo(memA?.overdueDays(now) ?? 0);
    });

    // Sort Bucket 2 (Unseen): Bloom's Taxonomy Difficulty Ramp
    // If subject mastery >= 75% OR user is boardReady -> HOTS/Hard items first.
    // Otherwise -> Foundational/Easy-Medium items first to build mastery cleanly.
    unseen.sort((a, b) {
      final mA = masteryFor(a.subject) ?? 0;
      final mB = masteryFor(b.subject) ?? 0;
      final hotsA = confidenceLevel == 'boardReady' || mA >= 75;
      final hotsB = confidenceLevel == 'boardReady' || mB >= 75;
      final rankA = hotsA ? -a.difficulty.index : a.difficulty.index;
      final rankB = hotsB ? -b.difficulty.index : b.difficulty.index;
      return rankA.compareTo(rankB);
    });

    // Sort Bucket 3 (Mastered): oldest reviewed first
    mastered.sort((a, b) {
      final isoA = memoryStates[a.id]?.lastAttemptIso ?? '';
      final isoB = memoryStates[b.id]?.lastAttemptIso ?? '';
      return isoA.compareTo(isoB);
    });

    final dueQuota = (targetCount * 0.4).round();
    final unseenQuota = (targetCount * 0.4).round();
    final masteredQuota = (targetCount - dueQuota - unseenQuota).clamp(0, targetCount);

    final selected = <LptQuestion>[];
    final usedIds = <String>{};

    void takeFrom(List<LptQuestion> source, int limit) {
      for (final q in source) {
        if (selected.length >= targetCount || limit <= 0) break;
        if (usedIds.add(q.id)) {
          selected.add(q);
          limit--;
        }
      }
    }

    takeFrom(dueOrMissed, dueQuota);
    takeFrom(unseen, unseenQuota);
    takeFrom(mastered, masteredQuota);

    // Fill any remaining slots if a bucket was smaller than its quota
    takeFrom(dueOrMissed, targetCount);
    takeFrom(unseen, targetCount);
    takeFrom(mastered, targetCount);

    return selected;
  }
}
