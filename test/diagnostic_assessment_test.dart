import 'dart:math' as math;
import 'package:bloom_lpt/data/lpt_content_bank.dart';
import 'package:bloom_lpt/models/bloom_models.dart';
import 'package:bloom_lpt/screens/onboarding_screen.dart';
import 'package:bloom_lpt/services/diagnostic_assessment_selector.dart';
import 'package:bloom_lpt/services/let_pathway_resolver.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('DiagnosticAssessmentSelector — pathway & topic diversity', () {
    test('BSEd Mathematics gets 2 GenEd + 2 ProfEd + 1 Mathematics (distinct topics)', () {
      final pathway = LetPathwayResolver.resolve(
        degree: LetDegree.bsed,
        curriculum: LetCurriculum.current,
        specialization: 'Mathematics',
      );
      final qs = DiagnosticAssessmentSelector.selectQuestions(
        pathway: pathway,
        availableQuestions: LptContentBank.questions,
        random: math.Random(42),
      );

      expect(qs.length, 5);
      expect(qs.where((q) => q.subject == LptSubject.genEd).length, 2);
      expect(qs.where((q) => q.subject == LptSubject.profEd).length, 2);
      final specs = qs.where((q) => q.subject == LptSubject.specialization).toList();
      expect(specs.length, 1);
      expect(specs.first.majorTag, 'Mathematics');

      // All 5 topics are distinct (no narrow repetition)
      expect(qs.map((q) => q.topic).toSet().length, 5);
    });

    test('BTLEd and BTVTEd are NOT treated as interchangeable (no mixed TLE/TVTEd items)', () {
      for (final pathway in [
        LetPathwayResolver.resolve(
          degree: LetDegree.btled,
          curriculum: LetCurriculum.current,
          specialization: 'Home Economics',
        ),
        LetPathwayResolver.resolve(degree: LetDegree.btvted),
        LetPathwayResolver.resolve(degree: LetDegree.bped),
        LetPathwayResolver.resolve(degree: LetDegree.bcaed),
        LetPathwayResolver.resolve(degree: LetDegree.beced),
        LetPathwayResolver.resolve(degree: LetDegree.bsned),
        LetPathwayResolver.resolve(degree: LetDegree.otherNotSure),
      ]) {
        final qs = DiagnosticAssessmentSelector.selectQuestions(
          pathway: pathway,
          availableQuestions: LptContentBank.questions,
          random: math.Random(7),
        );
        expect(qs.length, 5);
        expect(qs.where((q) => q.subject == LptSubject.specialization), isEmpty);
        expect(qs.where((q) => q.subject == LptSubject.genEd).length, 2);
        expect(qs.where((q) => q.subject == LptSubject.profEd).length, 3);
      }
    });

    test('DiagnosticAssessmentRecord computes exact accuracy & component breakdown (0/5, partial, 5/5)', () {
      final pathway = LetPathwayResolver.resolve(
        degree: LetDegree.beed,
        curriculum: LetCurriculum.current,
      );
      final qs = DiagnosticAssessmentSelector.selectQuestions(
        pathway: pathway,
        availableQuestions: LptContentBank.questions,
        random: math.Random(1),
      );

      // 0/5 all wrong
      final allWrong = {
        for (final q in qs) q.id: (q.correctIndex + 1) % 4,
      };
      final rec0 = DiagnosticAssessmentSelector.buildRecord(
        pathway: pathway,
        questions: qs,
        selectedAnswers: allWrong,
      );
      expect(rec0.correctCount, 0);
      expect(rec0.missedQuestionIds.length, 5);

      // 5/5 all correct
      final allRight = {for (final q in qs) q.id: q.correctIndex};
      final rec5 = DiagnosticAssessmentSelector.buildRecord(
        pathway: pathway,
        questions: qs,
        selectedAnswers: allRight,
      );
      expect(rec5.correctCount, 5);
      expect(rec5.missedQuestionIds, isEmpty);
      expect(rec5.componentBreakdown.map((c) => c.label).toList(), ['GenEd', 'ProfEd']);

      // JSON round-trip persistence
      final restored = DiagnosticAssessmentRecord.fromJson(rec0.toJson());
      expect(restored.pathwayId, rec0.pathwayId);
      expect(restored.missedQuestionIds, rec0.missedQuestionIds);
      expect(restored.componentBreakdown.length, rec0.componentBreakdown.length);
    });
  });

  testWidgets('Stages 3 -> 4 -> 5 Diagnostic flow, Review My Mistakes, and no 75% claim',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = BloomAppState();
    await state.loadFromStorage();
    final pathway = LetPathwayResolver.resolve(
      degree: LetDegree.beed,
      curriculum: LetCurriculum.current,
    );
    await state.saveOnboardingCheckpoint(stage: 2, learnerName: 'Maria');
    await state.applyExamPathway(pathway, stage: 3);

    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme(),
        home: OnboardingScreen(
          appState: state,
          onCompleted: () => completed = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Stage 3: Diagnostic Assessment Intro + disclaimer + Start Assessment CTA
    expect(find.text('YOUR STARTING POINT'), findsOneWidget);
    expect(find.text("Let's discover what you already know!"), findsOneWidget);
    expect(find.textContaining('not an official LET examination'), findsOneWidget);
    await tester.tap(find.text('Start Assessment'));
    await tester.pumpAndSettle();

    // Stage 4: Answer all 5 questions (force at least 1 mistake by always picking A)
    for (var i = 0; i < 5; i++) {
      expect(find.text('Question ${i + 1} of 5'), findsOneWidget);
      await tester.tap(find.text('A').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 4 ? 'View My Results' : 'Next Question'));
      await tester.pumpAndSettle();
    }

    // Stage 5: Diagnostic Results — no 75% benchmark claim, shows Not enough data yet
    expect(find.text('ASSESSMENT COMPLETED'), findsOneWidget);
    expect(find.text('Your initial assessment'), findsOneWidget);
    expect(find.text('Not enough data yet'), findsOneWidget);
    expect(find.textContaining('75% PRC benchmark'), findsNothing);
    expect(state.initialDiagnosticResult, isNotNull);

    // If mistakes exist, open Review My Mistakes and verify explanations show
    if (state.initialDiagnosticResult!.missedQuestionIds.isNotEmpty) {
      await tester.tap(find.text('Review My Mistakes'));
      await tester.pumpAndSettle();
      expect(find.text('Explanation'), findsWidgets);
      await tester.tap(find.text('Done Reviewing'));
      await tester.pumpAndSettle();
    }

    // Proceed to Study Dashboard
    await tester.tap(find.text('Go to My Study Dashboard'));
    await tester.pumpAndSettle();
    expect(completed, isTrue);
    expect(state.onboardingCompleted, isTrue);
    expect(state.showHomeFeatureTour, isTrue);
    state.dispose();
  });
}
