import 'package:material_ui/material_ui.dart';
import 'config/supabase_config.dart';
import 'models/bloom_models.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/materials_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/quiz_hub_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/splash_screen.dart';
import 'services/supabase_sync_service.dart';
import 'state/bloom_app_state.dart';
import 'theme/bloom_theme.dart';
import 'widgets/bloom_components.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await SupabaseSyncService.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  } catch (_) {
    // Allow offline mode even if cloud initialization fails
  }
  runApp(const BloomLptApp());
}

class BloomLptApp extends StatefulWidget {
  const BloomLptApp({
    super.key,
    this.showSplash = true,
    this.bypassAuthForTest = false,
    this.skipOnboardingForTest = false,
  });

  final bool showSplash;
  final bool bypassAuthForTest;
  final bool skipOnboardingForTest;

  @override
  State<BloomLptApp> createState() => _BloomLptAppState();
}

class _BloomLptAppState extends State<BloomLptApp> with WidgetsBindingObserver {
  final BloomAppState _appState = BloomAppState();
  late bool _showingSplash = widget.showSplash;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appState.loadFromStorage().then((_) async {
      await _appState.syncPendingWidgetAnswer();
      await _appState.syncHomeWidget();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appState.reconcileStreakForToday();
      _appState.syncPendingWidgetAnswer();
      if (_appState.isSignedIn && _appState.hasPendingSync) {
        _appState.syncWithCloud();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        final Widget home;
        if (_showingSplash) {
          home = IntroSplashScreen(
            onContinue: () => setState(() => _showingSplash = false),
          );
        } else if (!_appState.isLoaded) {
          home = const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: BloomColors.primary),
            ),
          );
        } else if (!_appState.isSignedIn &&
            !_appState.isPreviewMode &&
            !widget.bypassAuthForTest) {
          home = AuthScreen(
            appState: _appState,
            onAuthenticated: () => setState(() {}),
          );
        } else if (!_appState.onboardingCompleted &&
            !widget.skipOnboardingForTest) {
          home = OnboardingScreen(
            appState: _appState,
            onCompleted: () => setState(() {}),
          );
        } else {
          home = BloomMainShell(
            appState: _appState,
            onReplaySplash: () => setState(() => _showingSplash = true),
          );
        }

        return MaterialApp(
          title: 'Daisies&Drills',
          debugShowCheckedModeBanner: false,
          theme: buildBloomTheme(),
          darkTheme: buildBloomDarkTheme(),
          themeMode: _appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(_appState.textScale),
                disableAnimations: _appState.reducedMotion,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: home,
        );
      },
    );
  }
}

/// Simplified 4-tab main shell: Home, Learn, Practice, Progress.
/// Profile & Settings open cleanly from the top-right Profile icon.
class BloomMainShell extends StatefulWidget {
  const BloomMainShell({
    super.key,
    required this.appState,
    required this.onReplaySplash,
  });

  final BloomAppState appState;
  final VoidCallback onReplaySplash;

  @override
  State<BloomMainShell> createState() => _BloomMainShellState();
}

class _BloomMainShellState extends State<BloomMainShell> {
  int _tabIndex = 0;
  // Lazy-instantiate tabs only once visited to minimize startup work on low-end phones.
  final Set<int> _visitedTabs = {0};

  void _selectTab(int index) {
    setState(() {
      _tabIndex = index;
      _visitedTabs.add(index);
    });
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          appState: widget.appState,
          onReplaySplash: widget.onReplaySplash,
          onExitPreviewToAuth: () => widget.appState.exitPreviewMode(),
          onOpenProgress: () => _selectTab(3),
          onOpenSavedQuestions: () {
            final saved = widget.appState.bookmarkedQuestions;
            if (saved.isNotEmpty) {
              _launchQuiz(
                quizKey: 'bookmarked_items',
                title: 'Saved Questions',
                subtitle: 'Bookmarked Review',
                questions: saved,
                mode: QuizMode.practice,
              );
            }
          },
        ),
      ),
    );
  }

  void _launchQuiz({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
    int? customDurationSeconds,
    InProgressQuizDraft? draft,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PracticeQuizScreen(
          appState: widget.appState,
          quizKey: quizKey,
          title: title,
          subtitle: subtitle,
          questions: questions,
          mode: mode,
          subject: subject,
          customDurationSeconds: customDurationSeconds,
          initialDraft: draft,
        ),
      ),
    );
  }

  void _resumeDraft() {
    final draft = widget.appState.inProgressDraft;
    if (draft == null) return;
    final qs = widget.appState.questionsByIds(draft.questionIds);
    if (qs.isEmpty) {
      widget.appState.clearQuizDraft();
      return;
    }
    _launchQuiz(
      quizKey: draft.quizKey,
      title: draft.title,
      subtitle: draft.subtitle,
      questions: qs,
      mode: draft.mode,
      subject: draft.subject,
      draft: draft,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final screens = [
          RepaintBoundary(
            child: HomeDashboardScreen(
              appState: widget.appState,
              onNavigateTab: _selectTab,
              onOpenProfile: _openProfile,
              onStartQuiz: _launchQuiz,
              onResumeDraft: _resumeDraft,
              onCreateAccountFromPreview: () =>
                  widget.appState.exitPreviewMode(),
            ),
          ),
          _visitedTabs.contains(1)
              ? RepaintBoundary(
                  child: StudyMaterialsScreen(
                    appState: widget.appState,
                    onOpenProfile: _openProfile,
                    onStartQuiz: _launchQuiz,
                  ),
                )
              : const SizedBox.shrink(),
          _visitedTabs.contains(2)
              ? RepaintBoundary(
                  child: QuizHubScreen(
                    appState: widget.appState,
                    onOpenProfile: _openProfile,
                    onStartQuiz: _launchQuiz,
                  ),
                )
              : const SizedBox.shrink(),
          _visitedTabs.contains(3)
              ? RepaintBoundary(
                  child: MyProgressScreen(
                    appState: widget.appState,
                    onOpenProfile: _openProfile,
                    onDrillWeakestTopic: (subject) {
                      _launchQuiz(
                        quizKey: 'weak_${subject.name}',
                        title: '${subject.shortLabel} Focus Practice',
                        subtitle: subject.fullLabel,
                        questions: widget.appState.buildAdaptiveDrill(
                          subject: subject,
                        ),
                        mode: QuizMode.practice,
                        subject: subject,
                      );
                    },
                  ),
                )
              : const SizedBox.shrink(),
        ];

        return Scaffold(
          backgroundColor: cs.surface,
          body: IndexedStack(
            index: _tabIndex,
            children: screens,
          ),
          bottomNavigationBar: BloomBottomNavBar(
            currentIndex: _tabIndex,
            isFilipino: widget.appState.isFilipino,
            onTap: _selectTab,
          ),
        );
      },
    );
  }
}
