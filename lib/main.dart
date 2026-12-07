import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'config/supabase_config.dart';
import 'models/bloom_models.dart';
import 'screens/auth_screen.dart';
import 'screens/community_screen.dart';
import 'screens/home_screen.dart';
import 'screens/materials_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/quiz_hub_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/splash_screen.dart';
import 'services/device_performance_service.dart';
import 'services/home_widget_bridge.dart';
import 'services/supabase_sync_service.dart';
import 'state/bloom_app_state.dart';
import 'theme/bloom_theme.dart';
import 'widgets/bloom_components.dart';
import 'widgets/feature_spotlight_tour.dart';

void _logDebug(String message) {
  if (!kReleaseMode) {
    debugPrint(message);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Global live error & warning tracker for terminal / Android logcat (debug only)
  FlutterError.onError = (FlutterErrorDetails details) {
    if (!kReleaseMode) {
      FlutterError.presentError(details);
      _logDebug('[BLOOM_ERROR][FLUTTER] ${details.exceptionAsString()}');
    }
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    _logDebug('[BLOOM_ERROR][ASYNC] $error\n$stack');
    return true;
  };

  await DevicePerformanceService.initialize();
  final perf = DevicePerformanceService.profile;
  _logDebug(
    '[BLOOM_PERF] tier=${perf.tier.name} ram=${perf.totalRamMb}MB '
    'lowRam=${perf.isLowRamDevice} cores=${perf.cpuCores} '
    'imgCache=${perf.imageCacheMaxBytes >> 20}MB',
  );
  try {
    await SupabaseSyncService.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  } catch (e) {
    _logDebug('[BLOOM_WARN][SUPABASE] Offline startup fallback: $e');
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
  double _splashProgress = 0.1;
  String _splashStatus = 'Loading your study profile...';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrapApp();
  }

  void _updateSplash(double progress, String status) {
    if (!mounted) return;
    setState(() {
      _splashProgress = progress;
      _splashStatus = status;
    });
  }

  Future<void> _bootstrapApp() async {
    _updateSplash(0.15, 'Loading your study profile...');
    await _appState.loadFromStorage();
    if (!mounted) return;

    _updateSplash(0.45, 'Preparing your daily drills...');
    try {
      await _appState.syncPendingWidgetAnswer();
      if (!mounted) return;
      await _appState.syncHomeWidget();
    } catch (e) {
      _logDebug('[BLOOM_WARN][INIT] Widget sync skipped: $e');
    }
    if (!mounted) return;

    _updateSplash(0.70, 'Checking study reminders...');
    try {
      if (_appState.studyRemindersEnabled) {
        await HomeWidgetBridge.scheduleDailyReminder(
          enabled: true,
          hour: _appState.studyReminderHour,
          minute: _appState.studyReminderMinute,
        );
      }
    } catch (e) {
      _logDebug('[BLOOM_WARN][INIT] Reminder schedule skipped: $e');
    }
    if (!mounted) return;

    if (!widget.bypassAuthForTest) {
      _updateSplash(0.88, 'Checking connection...');
      try {
        await _appState
            .checkConnectivity(syncIfOnline: false)
            .timeout(const Duration(seconds: 3));
      } catch (e) {
        _logDebug('[BLOOM_WARN][INIT] Connectivity check skipped: $e');
      }
      if (!mounted) return;
    }

    _updateSplash(1.0, 'Ready to bloom!');
    if (_showingSplash) {
      if (!_appState.reducedMotion) {
        await Future<void>.delayed(const Duration(milliseconds: 280));
      }
      if (mounted) {
        setState(() => _showingSplash = false);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appState.reconcileStreakForToday();
      _appState.syncPendingWidgetAnswer();
      _appState.checkConnectivity();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _appState.flushPendingSave();
    }
  }

  @override
  void didHaveMemoryPressure() {
    DevicePerformanceService.handleMemoryPressure();
    _appState.trimRuntimeCaches();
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
            key: const ValueKey('root_splash'),
            progress: _splashProgress,
            statusText: _splashStatus,
          );
        } else if (!_appState.isLoaded) {
          home = const Scaffold(
            key: ValueKey('root_loading'),
            body: Center(
              child: CircularProgressIndicator(color: BloomColors.primary),
            ),
          );
        } else if (!_appState.isSignedIn &&
            !_appState.isVerifyLaterSession &&
            !_appState.isPreviewMode &&
            !widget.bypassAuthForTest) {
          home = AuthScreen(
            key: const ValueKey('root_auth'),
            appState: _appState,
            onAuthenticated: () => setState(() {}),
          );
        } else if (!_appState.onboardingCompleted &&
            !widget.skipOnboardingForTest) {
          home = OnboardingScreen(
            key: const ValueKey('root_onboarding'),
            appState: _appState,
            onCompleted: () => setState(() {}),
          );
        } else {
          home = BloomMainShell(
            key: const ValueKey('root_shell'),
            appState: _appState,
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
          home: AnimatedSwitcher(
            duration: _appState.reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: home,
          ),
        );
      },
    );
  }
}

/// Clean Pro 5-tab main shell matching Stitch "Home Dashboard (Clean Pro)":
/// 0: Home, 1: Learn, 2: Bloom (Community), 3: Practice, 4: Profile.
class BloomMainShell extends StatefulWidget {
  const BloomMainShell({
    super.key,
    required this.appState,
  });

  final BloomAppState appState;

  @override
  State<BloomMainShell> createState() => _BloomMainShellState();
}

class _BloomMainShellState extends State<BloomMainShell> {
  int _tabIndex = 0;
  DateTime? _lastRoutePushAt;
  // Lazy-instantiate tabs only once visited to minimize startup work on low-end phones.
  final Set<int> _visitedTabs = {0};
  QuizMode? _requestedPracticeMode;
  int _practiceModeRequestToken = 0;

  // GlobalKeys for the one-shot darkened Core Feature Spotlight Tour
  final GlobalKey _dailyGoalTourKey = GlobalKey();
  final GlobalKey _upNextTourKey = GlobalKey();
  final GlobalKey _bloomTabTourKey = GlobalKey();
  final GlobalKey _navBarTourKey = GlobalKey();

  bool _canPushRoute() {
    final now = DateTime.now();
    if (_lastRoutePushAt != null &&
        now.difference(_lastRoutePushAt!).inMilliseconds < 300) {
      return false;
    }
    _lastRoutePushAt = now;
    return true;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Do not interrupt the one-shot Home Core Feature Tour with a permission dialog
      if (!widget.appState.showHomeFeatureTour) {
        _maybeRequestNotificationApproval();
      }
    });
  }

  /// After install / first entry into the dashboard, asks the user's approval
  /// before invoking Android's system POST_NOTIFICATIONS permission dialog.
  Future<void> _maybeRequestNotificationApproval() async {
    if (!mounted || widget.appState.notificationPromptShown) return;
    final hasPerm = await HomeWidgetBridge.checkNotificationPermission();
    // `null` means non-Android or test environment; `true` means already granted.
    if (hasPerm != false || !mounted) return;

    await widget.appState.markNotificationPromptShown();
    if (!mounted) return;

    final cs = Theme.of(context).colorScheme;
    final approve = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BloomRadius.xl),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.primaryContainer,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.notifications_active_outlined,
                size: 20,
                color: cs.secondary,
              ),
            ),
            const SizedBox(width: BloomSpacing.md),
            Expanded(
              child: Text(
                'Allow Study Reminders?',
                style: BloomTypography.titleLg(color: cs.secondary),
              ),
            ),
          ],
        ),
        content: Text(
          'Allow Daisies&Drills to send gentle pop-up reminders for your daily LPT mini drills and streak alerts. You can turn them off anytime in Profile.',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not Now'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: BloomColors.onPrimary,
              elevation: 0,
            ),
            child: const Text('Allow Notifications'),
          ),
        ],
      ),
    );

    if (approve == true) {
      final granted = await HomeWidgetBridge.requestNotificationPermission();
      if (granted) {
        await widget.appState.setStudyRemindersEnabled(true);
      }
    }
  }

  void _selectTab(int index) {
    setState(() {
      _tabIndex = index;
      _visitedTabs.add(index);
    });
  }

  void _openPracticeWithMode(QuizMode mode) {
    setState(() {
      _requestedPracticeMode = mode;
      _practiceModeRequestToken++;
      _tabIndex = 3;
      _visitedTabs.add(3);
    });
  }

  void _openProfile() {
    _selectTab(4);
  }

  void _openProgress() {
    if (!_canPushRoute()) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => Scaffold(
          backgroundColor: Theme.of(routeCtx).colorScheme.surface,
          appBar: AppBar(
            title: Text(widget.appState.tr('My Progress', 'Aking Progreso')),
          ),
          body: MyProgressScreen(
            appState: widget.appState,
            onOpenProfile: () {
              Navigator.of(routeCtx).pop();
              _selectTab(4);
            },
            onDrillWeakestTopic: (subject) {
              _lastRoutePushAt = null;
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
        ),
      ),
    );
  }

  void _openModule(StudyModule module) {
    showStudyModuleReader(
      context: context,
      appState: widget.appState,
      module: module,
      onStartQuiz: _launchQuiz,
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
    bool isStarterWarmup = false,
  }) {
    if (!_canPushRoute()) return;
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
          isStarterWarmup: isStarterWarmup,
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
              onOpenProgress: _openProgress,
              onOpenModule: _openModule,
              onStartQuiz: _launchQuiz,
              onOpenPracticeMode: _openPracticeWithMode,
              onResumeDraft: _resumeDraft,
              onCreateAccountFromPreview: () =>
                  widget.appState.exitPreviewMode(),
              dailyGoalTourKey: _dailyGoalTourKey,
              upNextTourKey: _upNextTourKey,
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
                  child: BloomCommunityScreen(
                    appState: widget.appState,
                    onOpenProfile: _openProfile,
                  ),
                )
              : const SizedBox.shrink(),
          _visitedTabs.contains(3)
              ? RepaintBoundary(
                  child: QuizHubScreen(
                    appState: widget.appState,
                    onOpenProfile: _openProfile,
                    onStartQuiz: _launchQuiz,
                    requestedMode: _requestedPracticeMode,
                    requestToken: _practiceModeRequestToken,
                  ),
                )
              : const SizedBox.shrink(),
          _visitedTabs.contains(4)
              ? RepaintBoundary(
                  child: ProfileScreen(
                    appState: widget.appState,
                    onExitPreviewToAuth: () =>
                        widget.appState.exitPreviewMode(),
                    onOpenHome: () => _selectTab(0),
                    onOpenProgress: _openProgress,
                    onOpenSavedQuestions: () {
                      final saved = widget.appState.bookmarkedQuestions;
                      if (saved.isNotEmpty) {
                        _lastRoutePushAt = null;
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
                )
              : const SizedBox.shrink(),
        ];

        final showTour = widget.appState.showHomeFeatureTour && _tabIndex == 0;

        return Stack(
          children: [
            Scaffold(
              backgroundColor: cs.surface,
              body: IndexedStack(
                index: _tabIndex,
                children: screens,
              ),
              bottomNavigationBar: KeyedSubtree(
                key: _navBarTourKey,
                child: BloomBottomNavBar(
                  currentIndex: _tabIndex,
                  isFilipino: widget.appState.isFilipino,
                  onTap: _selectTab,
                  bloomButtonTourKey: _bloomTabTourKey,
                ),
              ),
            ),
            if (showTour)
              Positioned.fill(
                child: BloomFeatureSpotlightOverlay(
                  steps: [
                    SpotlightStep(
                      targetKey: _dailyGoalTourKey,
                      icon: Icons.track_changes_rounded,
                      title: 'Daily Study Goal & Live Stats',
                      description:
                          'Track your daily question target, accuracy, and PRC coverage at a glance. Tap the metrics strip anytime for detailed analytics.',
                      borderRadius: 20,
                    ),
                    SpotlightStep(
                      targetKey: _upNextTourKey,
                      icon: Icons.auto_awesome,
                      title: 'Smart "Up Next" Study Guide',
                      description:
                          'Never wonder what to study next — Bloom LPT automatically recommends your highest-impact drill or reviewer.',
                      borderRadius: 20,
                    ),
                    SpotlightStep(
                      targetKey: _bloomTabTourKey,
                      icon: Icons.local_florist_rounded,
                      title: 'Bloom Community',
                      description:
                          'Tap the Daisy button anytime to share LPT mnemonics, notes, and study tips with fellow Future LPTs.',
                      padding: 10,
                      borderRadius: 999,
                    ),
                    SpotlightStep(
                      targetKey: _navBarTourKey,
                      icon: Icons.explore_outlined,
                      title: 'Learn, Practice & Profile',
                      description:
                          'Jump between 19 PRC reviewers, 435+ topic drills & timed mock exams, and your social study profile anytime.',
                      padding: 4,
                      borderRadius: 16,
                    ),
                  ],
                  onFinish: () {
                    widget.appState.dismissHomeFeatureTour();
                    _maybeRequestNotificationApproval();
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
