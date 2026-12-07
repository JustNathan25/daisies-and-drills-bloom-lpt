import 'dart:math' as math;
import '../models/bloom_models.dart';
import 'let_pathway_resolver.dart';

/// Pathway-based 5-question Initial Diagnostic Assessment selector.
///
/// Guarantees:
/// - Selects strictly according to the Stage 2 [LetExamPathwayAssignment].
/// - Never assigns questions from an unrelated specialization or defaults to English.
/// - Never treats BTLEd and BTVTEd (or BPEd/BCAEd vs MAPEH) as interchangeable.
/// - Enforces sub-category / topic diversity and mixes cognitive demands.
/// - Does NOT force 30/50/20 mock-exam difficulty quotas onto a 5-item diagnostic.
abstract final class DiagnosticAssessmentSelector {
  static const int diagnosticItemCount = 5;

  /// Selects 5 balanced introductory questions for [pathway] from [availableQuestions].
  static List<LptQuestion> selectQuestions({
    required LetExamPathwayAssignment pathway,
    required List<LptQuestion> availableQuestions,
    math.Random? random,
  }) {
    final rng = random ?? math.Random();
    final validPool = availableQuestions
        .where(
          (q) =>
              q.reviewStatus == QuestionReviewStatus.published &&
              q.choices.length == 4 &&
              q.correctIndex >= 0 &&
              q.correctIndex < q.choices.length &&
              q.rationale.trim().isNotEmpty,
        )
        .toList(growable: false);

    final profEdPool = validPool
        .where((q) => q.subject == LptSubject.profEd)
        .toList(growable: false);
    final genEdPool = validPool
        .where((q) => q.subject == LptSubject.genEd)
        .toList(growable: false);

    // Only include a Specialization item when the pathway has an isolated,
    // non-conflated specialization pool (or explicit pathway_id tag match).
    final specTag = pathway.diagnosticSpecializationTag;
    final specPool = validPool.where((q) {
      if (q.subject != LptSubject.specialization) return false;
      if (q.pathwayIds != null && q.pathwayIds!.contains(pathway.pathwayId)) {
        return true;
      }
      if (specTag == null || specTag.isEmpty) return false;
      return q.majorTag != null &&
          q.majorTag!.toLowerCase() == specTag.toLowerCase();
    }).toList(growable: false);

    final picked = <LptQuestion>[];
    final usedIds = <String>{};
    final usedSubCategories = <String>{};
    final usedTopics = <String>{};
    final usedBloomLevels = <BloomLevel>{};

    void pickDiverse(List<LptQuestion> source, int count) {
      if (source.isEmpty || count <= 0) return;
      final shuffled = List<LptQuestion>.from(source)..shuffle(rng);

      for (var n = 0; n < count && picked.length < diagnosticItemCount; n++) {
        // Tier 1: distinct subCategory + distinct topic + distinct Bloom level
        LptQuestion? chosen = _firstMatch(
          shuffled,
          (q) =>
              !usedIds.contains(q.id) &&
              !usedSubCategories.contains(q.subCategory) &&
              !usedTopics.contains(q.topic) &&
              !usedBloomLevels.contains(q.bloomLevel),
        );
        // Tier 2: distinct subCategory + distinct topic
        chosen ??= _firstMatch(
          shuffled,
          (q) =>
              !usedIds.contains(q.id) &&
              !usedSubCategories.contains(q.subCategory) &&
              !usedTopics.contains(q.topic),
        );
        // Tier 3: distinct topic
        chosen ??= _firstMatch(
          shuffled,
          (q) => !usedIds.contains(q.id) && !usedTopics.contains(q.topic),
        );
        // Tier 4: any remaining unused item in this component
        chosen ??= _firstMatch(shuffled, (q) => !usedIds.contains(q.id));

        if (chosen == null) break;
        picked.add(chosen);
        usedIds.add(chosen.id);
        usedSubCategories.add(chosen.subCategory);
        usedTopics.add(chosen.topic);
        usedBloomLevels.add(chosen.bloomLevel);
      }
    }

    if (specPool.isNotEmpty) {
      // Pathways with a verified isolated specialization pool: 2 GenEd + 2 ProfEd + 1 Spec
      pickDiverse(genEdPool, 2);
      pickDiverse(profEdPool, 2);
      pickDiverse(specPool, 1);
    } else {
      // Core / Generalist / Pending-validation pathways: 2 GenEd + 3 ProfEd
      pickDiverse(genEdPool, 2);
      pickDiverse(profEdPool, 3);
    }

    // Safety top-up from GenEd/ProfEd only (never pull unrelated specialization items)
    if (picked.length < diagnosticItemCount) {
      pickDiverse([...profEdPool, ...genEdPool], diagnosticItemCount - picked.length);
    }

    return picked;
  }

  /// Builds the structured [DiagnosticAssessmentRecord] from the learner's answers.
  /// Displays only components actually present in [questions].
  static DiagnosticAssessmentRecord buildRecord({
    required LetExamPathwayAssignment pathway,
    required List<LptQuestion> questions,
    required Map<String, int> selectedAnswers,
    DateTime? completedAt,
  }) {
    var correct = 0;
    final missedIds = <String>[];
    final missedTopics = <String>[];
    final seenMissedTopics = <String>{};

    // Preserve display order: GenEd -> ProfEd -> Specialization
    final componentTotals = <String, int>{};
    final componentCorrect = <String, int>{};

    for (final q in questions) {
      final compLabel = componentLabelFor(q, pathway);
      componentTotals[compLabel] = (componentTotals[compLabel] ?? 0) + 1;
      componentCorrect.putIfAbsent(compLabel, () => 0);

      final isCorrect = selectedAnswers[q.id] == q.correctIndex;
      if (isCorrect) {
        correct++;
        componentCorrect[compLabel] = (componentCorrect[compLabel] ?? 0) + 1;
      } else {
        missedIds.add(q.id);
        final topicLabel = '${q.subCategory} — ${q.topic}';
        if (seenMissedTopics.add(topicLabel)) {
          missedTopics.add(topicLabel);
        }
      }
    }

    final breakdown = [
      for (final entry in componentTotals.entries)
        DiagnosticComponentScore(
          label: entry.key,
          correct: componentCorrect[entry.key] ?? 0,
          total: entry.value,
        ),
    ];

    return DiagnosticAssessmentRecord(
      pathwayId: pathway.pathwayId,
      pathwayTitle: pathway.pathwayTitle,
      questionIds: questions.map((q) => q.id).toList(growable: false),
      selectedAnswers: Map<String, int>.from(selectedAnswers),
      missedQuestionIds: missedIds,
      missedTopics: missedTopics,
      componentBreakdown: breakdown,
      correctCount: correct,
      totalItems: questions.length,
      completedAtIso: (completedAt ?? DateTime.now()).toIso8601String(),
    );
  }

  static String componentLabelFor(
    LptQuestion q,
    LetExamPathwayAssignment pathway,
  ) {
    return switch (q.subject) {
      LptSubject.genEd => 'GenEd',
      LptSubject.profEd => 'ProfEd',
      LptSubject.specialization =>
        pathway.displaySpecialization ?? q.majorTag ?? 'Specialization',
    };
  }

  static LptQuestion? _firstMatch(
    List<LptQuestion> items,
    bool Function(LptQuestion) predicate,
  ) {
    for (final item in items) {
      if (predicate(item)) return item;
    }
    return null;
  }
}
