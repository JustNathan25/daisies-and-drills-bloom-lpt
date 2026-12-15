import 'package:bloom_lpt/data/lpt_content_bank.dart';
import 'package:bloom_lpt/main.dart';
import 'package:bloom_lpt/models/bloom_models.dart';
import 'package:bloom_lpt/screens/auth_screen.dart';
import 'package:bloom_lpt/screens/onboarding_screen.dart';
import 'package:bloom_lpt/screens/profile_screen.dart';
import 'package:bloom_lpt/screens/quiz_result_screen.dart';
import 'package:bloom_lpt/screens/quiz_screen.dart';
import 'package:bloom_lpt/screens/splash_screen.dart';
import 'package:bloom_lpt/screens/widget_settings_screen.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Multi-device viewport & accessibility matrix:
/// - 320x568: Smallest budget Android / iPhone SE 1st gen
/// - 360x640 (1.15x text): Budget 720p phone with Large text accessibility
/// - 390x844: Standard modern phone
/// - 667x375: Landscape phone (short height)
/// - 768x1024: Tablet portrait
const List<({
  String name,
  Size size,
  double textScale,
  EdgeInsets viewPadding,
  TargetPlatform platform,
})> _viewports = [
  (
    name: 'Tiny 320x568 (iPhone SE 1st / Budget Android)',
    size: Size(320, 568),
    textScale: 1.0,
    viewPadding: EdgeInsets.zero,
    platform: TargetPlatform.android,
  ),
  (
    name: 'Compact 360x640 + LargeText',
    size: Size(360, 640),
    textScale: 1.15,
    viewPadding: EdgeInsets.only(top: 24, bottom: 16),
    platform: TargetPlatform.android,
  ),
  (
    name: 'iPhone 15 Pro 393x852 (Dynamic Island + Home Indicator)',
    size: Size(393, 852),
    textScale: 1.0,
    viewPadding: EdgeInsets.only(top: 59, bottom: 34),
    platform: TargetPlatform.iOS,
  ),
  (
    name: 'Landscape 667x375 (iPhone SE Landscape)',
    size: Size(667, 375),
    textScale: 1.0,
    viewPadding: EdgeInsets.only(left: 44, right: 44, bottom: 21),
    platform: TargetPlatform.iOS,
  ),
  (
    name: 'iPad / Tablet 768x1024',
    size: Size(768, 1024),
    textScale: 1.0,
    viewPadding: EdgeInsets.only(top: 24, bottom: 20),
    platform: TargetPlatform.iOS,
  ),
];

Future<void> _pumpInViewport(
  WidgetTester tester, {
  required Size size,
  required double textScale,
  EdgeInsets viewPadding = EdgeInsets.zero,
  TargetPlatform platform = TargetPlatform.android,
  required Widget child,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final errors = <FlutterErrorDetails>[];
  final prevOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    errors.add(details);
  };

  try {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme().copyWith(platform: platform),
        builder: (context, widget) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            padding: viewPadding,
            viewPadding: viewPadding,
          ),
          child: widget!,
        ),
        home: child,
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  } finally {
    FlutterError.onError = prevOnError;
  }

  if (errors.isNotEmpty) {
    final summary = errors.map((e) => e.toString()).join('\n---\n');
    fail('Layout/Render errors on ${size.width.toInt()}x${size.height.toInt()} '
        '(scale $textScale):\n$summary');
  }
}

Future<BloomAppState> _buildPopulatedState() async {
  SharedPreferences.setMockInitialValues({});
  final state = BloomAppState();
  await state.loadFromStorage();
  await state.completeOnboarding(
    learnerName: 'Nathaniel Bartholomew Languido-Dela Cruz',
    level: LptLevel.secondary,
    major: 'Technology and Livelihood Education',
    targetExamDate: DateTime.now().add(const Duration(days: 45)),
  );
  state.updateModuleProgress(state.modules.first.id, 0.45);
  state.toggleBookmark(state.allQuestions.first.id);
  state.setOfflineForTest(true);
  return state;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('1. Splash & Auth screens render cleanly across all viewports',
      (tester) async {
    for (final vp in _viewports) {
      await _pumpInViewport(
        tester,
        size: vp.size,
        textScale: vp.textScale,
        viewPadding: vp.viewPadding,
        platform: vp.platform,
        child: const IntroSplashScreen(
          progress: 0.65,
          statusText: 'Preparing your daily drills...',
        ),
      );

      final state = await _buildPopulatedState();
      await _pumpInViewport(
        tester,
        size: vp.size,
        textScale: vp.textScale,
        viewPadding: vp.viewPadding,
        platform: vp.platform,
        child: AuthScreen(appState: state, onAuthenticated: () {}),
      );
      state.dispose();
    }
  });

  testWidgets('2. Onboarding survey renders cleanly across all viewports',
      (tester) async {
    for (final vp in _viewports) {
      final state = await _buildPopulatedState();
      await _pumpInViewport(
        tester,
        size: vp.size,
        textScale: vp.textScale,
        viewPadding: vp.viewPadding,
        platform: vp.platform,
        child: OnboardingScreen(appState: state, onCompleted: () {}),
      );
      state.dispose();
    }
  });

  testWidgets('3. Main tabs (Home, Learn, Practice, Profile) render cleanly across all viewports',
      (tester) async {
    for (final vp in _viewports) {
      final state = await _buildPopulatedState();
      await state.skipStarterChecklist();
      await _pumpInViewport(
        tester,
        size: vp.size,
        textScale: vp.textScale,
        viewPadding: vp.viewPadding,
        platform: vp.platform,
        child: BloomMainShell(appState: state),
      );

      for (final tabLabel in ['Learn', 'Practice', 'Profile', 'Home']) {
        final errors = <FlutterErrorDetails>[];
        final prev = FlutterError.onError;
        FlutterError.onError = (d) => errors.add(d);
        try {
          await tester.tap(find.text(tabLabel));
          await tester.pumpAndSettle(const Duration(milliseconds: 200));
        } finally {
          FlutterError.onError = prev;
        }
        if (errors.isNotEmpty) {
          fail('Tab "$tabLabel" overflowed on ${vp.name}:\n'
              '${errors.map((e) => e.toString()).join('\n')}');
        }
      }
      state.dispose();
    }
  });

  testWidgets('4. Profile & Widget Settings render cleanly across all viewports',
      (tester) async {
    for (final vp in _viewports) {
      final state = await _buildPopulatedState();
      await _pumpInViewport(
        tester,
        size: vp.size,
        textScale: vp.textScale,
        viewPadding: vp.viewPadding,
        platform: vp.platform,
        child: ProfileScreen(
          appState: state,
          onExitPreviewToAuth: () {},
        ),
      );

      await _pumpInViewport(
        tester,
        size: vp.size,
        textScale: vp.textScale,
        viewPadding: vp.viewPadding,
        platform: vp.platform,
        child: HomeWidgetSettingsScreen(appState: state),
      );
      state.dispose();
    }
  });

  testWidgets('5. Timed Quiz & Result screens render cleanly across all viewports',
      (tester) async {
    final questions = LptContentBank.questions.take(5).toList();
    final sampleResult = QuizAttemptResult(
      quizKey: 'resp_test',
      title: 'PRC Mock Examination (Secondary)',
      subtitle: 'General + Professional Education',
      mode: QuizMode.mockExam,
      questions: questions,
      selectedAnswers: {questions[0].id: questions[0].correctIndex},
      duration: const Duration(seconds: 185),
    );

    for (final vp in _viewports) {
      final state = await _buildPopulatedState();
      await _pumpInViewport(
        tester,
        size: vp.size,
        textScale: vp.textScale,
        viewPadding: vp.viewPadding,
        platform: vp.platform,
        child: PracticeQuizScreen(
          appState: state,
          quizKey: 'resp_test',
          title: 'PRC Mock Examination (Secondary)',
          subtitle: 'Timed Simulation',
          questions: questions,
          mode: QuizMode.mockExam,
          customDurationSeconds: 600,
        ),
      );

      await _pumpInViewport(
        tester,
        size: vp.size,
        textScale: vp.textScale,
        viewPadding: vp.viewPadding,
        platform: vp.platform,
        child: QuizResultScreen(
          appState: state,
          result: sampleResult,
        ),
      );
      state.dispose();
    }
  });
}
