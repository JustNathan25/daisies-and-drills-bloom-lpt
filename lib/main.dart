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
    // Allow offline guest mode even if cloud initialization fails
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
    _appState.loadFromStorage();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appState.reconcileStreakForToday();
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
            backgroundColor: BloomColors.surface,
            body: Center(
              child: CircularProgressIndicator(color: BloomColors.primary),
            ),
          );
        } else if (!_appState.isSignedIn && !widget.bypassAuthForTest) {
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
          home: home,
        );
      },
    );
  }
}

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

  void _launchDrill({
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    LptSubject? subject,
    bool isTimedExam = false,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PracticeQuizScreen(
          appState: widget.appState,
          title: title,
          subtitle: subtitle,
          questions: questions,
          subject: subject,
          isTimedExam: isTimedExam,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final screens = [
          HomeDashboardScreen(
            appState: widget.appState,
            onNavigateTab: (index) => setState(() => _tabIndex = index),
            onStartDrill: _launchDrill,
          ),
          StudyMaterialsScreen(
            appState: widget.appState,
            onStartDrill: _launchDrill,
          ),
          QuizHubScreen(
            appState: widget.appState,
            onStartDrill: _launchDrill,
          ),
          MyProgressScreen(
            appState: widget.appState,
            onDrillWeakestTopic: (subject) {
              _launchDrill(
                title: '${subject.shortLabel} Focus Drill',
                subtitle: 'Weakest Topic Booster',
                questions: widget.appState.questionsForSubject(subject),
                subject: subject,
              );
            },
          ),
          ProfileScreen(
            appState: widget.appState,
            onReplaySplash: widget.onReplaySplash,
          ),
        ];

        return Scaffold(
          backgroundColor: BloomColors.surface,
          body: IndexedStack(
            index: _tabIndex,
            children: screens,
          ),
          bottomNavigationBar: BloomBottomNavBar(
            currentIndex: _tabIndex,
            onTap: (index) => setState(() => _tabIndex = index),
          ),
        );
      },
    );
  }
}
