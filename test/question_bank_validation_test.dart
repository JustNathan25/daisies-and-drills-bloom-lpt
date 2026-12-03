import 'package:bloom_lpt/data/lpt_content_bank.dart';
import 'package:bloom_lpt/models/bloom_models.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('1. Full 500+ PRC LET Question Bank integrity, uniqueness & distribution',
      () {
    final questions = LptContentBank.questions;
    expect(questions.length, greaterThanOrEqualTo(500));

    final seenIds = <String>{};
    final seenPrompts = <String>{};
    final bySubject = <LptSubject, int>{};
    final byProfEdCluster = <String, int>{};
    final byGenEdSubject = <String, int>{};
    final byMajor = <String, int>{};
    final byDifficulty = <QuestionDifficulty, int>{};
    final byBloom = <BloomLevel, int>{};
    final byCorrectIndex = <int, int>{};

    final validMajors = LptContentBank.secondaryMajors.toSet();
    final duplicatePrompts = <String>[];

    for (final q in questions) {
      // Unique non-empty ID
      expect(q.id.trim().isNotEmpty, isTrue, reason: 'Empty question ID');
      expect(
        seenIds.add(q.id),
        isTrue,
        reason: 'Duplicate question ID: ${q.id}',
      );

      // Unique normalized prompt
      final normPrompt = q.prompt
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      expect(normPrompt.length, greaterThan(10), reason: 'Short prompt: ${q.id}');
      if (!seenPrompts.add(normPrompt)) {
        duplicatePrompts.add('${q.id}: ${q.prompt}');
      }

      // 4 distinct non-empty choices & valid answer key
      expect(q.choices.length, 4, reason: 'Must have 4 choices: ${q.id}');
      final uniqueChoices =
          q.choices.map((c) => c.trim().toLowerCase()).toSet();
      expect(
        uniqueChoices.length,
        4,
        reason: 'Duplicate choices in ${q.id}: ${q.choices}',
      );
      for (final c in q.choices) {
        expect(c.trim().isNotEmpty, isTrue, reason: 'Empty choice in ${q.id}');
      }
      expect(
        q.correctIndex,
        inInclusiveRange(0, 3),
        reason: 'Invalid correctIndex in ${q.id}',
      );

      // Non-empty metadata
      expect(q.topic.trim().isNotEmpty, isTrue, reason: 'Empty topic: ${q.id}');
      expect(
        q.subCategory.trim().isNotEmpty,
        isTrue,
        reason: 'Empty subCategory: ${q.id}',
      );
      expect(
        q.rationale.trim().length,
        greaterThan(15),
        reason: 'Missing/short rationale: ${q.id}',
      );

      // Subject & specialization alignment
      bySubject[q.subject] = (bySubject[q.subject] ?? 0) + 1;
      byDifficulty[q.difficulty] = (byDifficulty[q.difficulty] ?? 0) + 1;
      byBloom[q.bloomLevel] = (byBloom[q.bloomLevel] ?? 0) + 1;
      byCorrectIndex[q.correctIndex] = (byCorrectIndex[q.correctIndex] ?? 0) + 1;

      if (q.subject == LptSubject.profEd) {
        expect(q.majorTag, isNull, reason: 'ProfEd must not have majorTag: ${q.id}');
        byProfEdCluster[q.subCategory] =
            (byProfEdCluster[q.subCategory] ?? 0) + 1;
      } else if (q.subject == LptSubject.genEd) {
        expect(q.majorTag, isNull, reason: 'GenEd must not have majorTag: ${q.id}');
        byGenEdSubject[q.subCategory] =
            (byGenEdSubject[q.subCategory] ?? 0) + 1;
      } else if (q.subject == LptSubject.specialization) {
        expect(
          validMajors.contains(q.majorTag),
          isTrue,
          reason: 'Invalid majorTag "${q.majorTag}" on ${q.id}',
        );
        byMajor[q.majorTag!] = (byMajor[q.majorTag!] ?? 0) + 1;
      }
    }

    expect(
      duplicatePrompts,
      isEmpty,
      reason: 'Duplicate prompts found:\n${duplicatePrompts.join('\n')}',
    );

    // Exact category targets
    expect(bySubject[LptSubject.profEd], greaterThanOrEqualTo(150));
    expect(bySubject[LptSubject.genEd], greaterThanOrEqualTo(100));
    expect(bySubject[LptSubject.specialization], greaterThanOrEqualTo(250));

    // All 5 ProfEd clusters, 5 GenEd subjects, and 9 Secondary majors covered
    expect(byProfEdCluster.length, 5);
    for (final entry in byProfEdCluster.entries) {
      expect(entry.value, greaterThanOrEqualTo(25), reason: entry.key);
    }
    expect(byGenEdSubject.length, 5);
    for (final entry in byGenEdSubject.entries) {
      expect(entry.value, greaterThanOrEqualTo(18), reason: entry.key);
    }
    expect(byMajor.length, 9);
    for (final major in LptContentBank.secondaryMajors) {
      expect(
        byMajor[major],
        greaterThanOrEqualTo(27),
        reason: 'Major $major under-represented',
      );
    }

    // All 3 difficulty levels and all 6 Bloom levels represented
    expect(byDifficulty[QuestionDifficulty.easy], greaterThan(50));
    expect(byDifficulty[QuestionDifficulty.moderate], greaterThan(100));
    expect(byDifficulty[QuestionDifficulty.difficult], greaterThan(80));
    expect(byBloom.length, 6);

    // Print validation report for build logs
    // ignore: avoid_print
    print('=== QUESTION BANK VALIDATION REPORT ===');
    // ignore: avoid_print
    print('Total Validated Questions: ${questions.length}');
    // ignore: avoid_print
    print('By Subject: $bySubject');
    // ignore: avoid_print
    print('ProfEd Clusters: $byProfEdCluster');
    // ignore: avoid_print
    print('GenEd Subjects: $byGenEdSubject');
    // ignore: avoid_print
    print('Secondary Majors: $byMajor');
    // ignore: avoid_print
    print('By Difficulty: $byDifficulty');
    // ignore: avoid_print
    print('By Bloom Level: $byBloom');
    // ignore: avoid_print
    print('By Correct Index: $byCorrectIndex');
  });

  test('2. Specialization isolation, adaptive drills & SM-2 on expanded bank',
      () async {
    final state = BloomAppState();
    await state.loadFromStorage();

    // Test every one of the 9 Secondary majors isolates its own specialization items
    for (final major in LptContentBank.secondaryMajors) {
      await state.updateProfile(level: LptLevel.secondary, major: major);
      final specQs = state.questionsForSubject(LptSubject.specialization);
      expect(specQs.length, greaterThanOrEqualTo(27), reason: major);
      for (final q in specQs) {
        expect(q.majorTag, major);
      }

      // Adaptive drill returns unique items & works cleanly
      final drill = state.buildAdaptiveDrill(
        subject: LptSubject.specialization,
        count: 15,
      );
      expect(drill.length, 15);
      expect(drill.map((q) => q.id).toSet().length, 15);
    }

    // Elementary (BEEd) exposes 150 ProfEd + 100 GenEd = 250 items and 0 Specialization
    await state.updateProfile(level: LptLevel.elementary);
    expect(state.questionsForSubject(LptSubject.profEd).length, 150);
    expect(state.questionsForSubject(LptSubject.genEd).length, 100);
    expect(state.questionsForSubject(LptSubject.specialization), isEmpty);

    // Newly added question works with bookmarking & SM-2 tracking
    final expandedQ = state.allQuestions.firstWhere(
      (q) => q.id.contains('_exp_'),
    );
    state.toggleBookmark(expandedQ.id);
    expect(state.isBookmarked(expandedQ.id), isTrue);

    state.recordQuizResult(
      QuizAttemptResult(
        quizKey: 'exp_sm2_check',
        title: 'Expanded SM-2 Check',
        subtitle: expandedQ.subCategory,
        mode: QuizMode.practice,
        questions: [expandedQ],
        selectedAnswers: {expandedQ.id: expandedQ.correctIndex},
        duration: const Duration(seconds: 20),
      ),
    );
    final mem = state.memoryStateFor(expandedQ.id);
    expect(mem, isNotNull);
    expect(mem!.repetitions, 1);
    expect(mem.intervalDays, greaterThanOrEqualTo(1));
  });
}
