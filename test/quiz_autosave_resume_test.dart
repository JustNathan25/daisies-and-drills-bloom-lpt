import 'package:bloom_lpt/main.dart';
import 'package:bloom_lpt/models/bloom_models.dart';
import 'package:bloom_lpt/screens/quiz_screen.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Selecting an answer auto-saves quiz draft without explicit Save & Resume',
    (WidgetTester tester) async {
      final state = BloomAppState();
      await state.loadFromStorage();
      final questions = state.allQuestions.take(5).toList();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildBloomTheme(),
          home: PracticeQuizScreen(
            appState: state,
            quizKey: 'mock_autosave_test',
            title: 'Full Mock Exam',
            subtitle: 'PRC LET Simulation',
            questions: questions,
            mode: QuizMode.mockExam,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(state.inProgressDraft, isNull);

      // Tap choice A on Question 1 -> draft must auto-save immediately
      await tester.tap(find.text('A').first);
      await tester.pumpAndSettle();

      expect(state.inProgressDraft, isNotNull);
      expect(state.inProgressDraft!.quizKey, 'mock_autosave_test');
      expect(state.inProgressDraft!.mode, QuizMode.mockExam);
      expect(state.inProgressDraft!.selectedAnswers.length, 1);
      expect(state.inProgressDraft!.selectedAnswers[questions.first.id], 0);
    },
  );

  testWidgets(
    'Reopening app with an unfinished Mock Exam shows Continue pop-up and resumes cleanly',
    (WidgetTester tester) async {
      final state = BloomAppState();
      await state.loadFromStorage();
      final questions = state.allQuestions.take(5).toList();

      state.saveQuizDraft(
        InProgressQuizDraft(
          quizKey: 'mock_resume_test',
          title: 'PRC LET Mock Exam',
          subtitle: 'Secondary • English',
          mode: QuizMode.mockExam,
          questionIds: questions.map((q) => q.id).toList(),
          selectedAnswers: {questions[0].id: 1, questions[1].id: 2},
          currentIndex: 2,
          remainingSeconds: 1845,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildBloomTheme(),
          home: BloomMainShell(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('UNFINISHED SESSION SAVED'), findsOneWidget);
      expect(find.text('Continue your Mock Exam?'), findsOneWidget);
      expect(find.text('Continue Mock Exam'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);
      expect(find.text('Later'), findsOneWidget);

      // Tap Continue Mock Exam -> opens PracticeQuizScreen at saved item 3 of 5
      await tester.tap(find.text('Continue Mock Exam'));
      await tester.pumpAndSettle();

      expect(find.byType(PracticeQuizScreen), findsOneWidget);
      expect(find.text('PRC LET Mock Exam'), findsOneWidget);
    },
  );
}
