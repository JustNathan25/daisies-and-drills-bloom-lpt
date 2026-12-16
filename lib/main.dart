import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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

    _updateSplash(
      0.50,
      _appState.tr(
        'Preparing your daily drills...',
        'Inihahanda ang iyong mga daily drill...',
      ),
    );
    try {
      await _appState.syncPendingWidgetAnswer();
      if (!mounted) return;
      await _appState.syncHomeWidget();
    } catch (e) {
      _logDebug('[BLOOM_WARN][INIT] Widget sync skipped: $e');
    }
    if (!mounted) return;

    _updateSplash(
      0.80,
      _appState.tr(
        'Checking study reminders...',
        'Sinusuri ang iyong mga paalala...',
      ),
    );
    try {
      await _appState.refreshNotificationPermissionAndSync();
    } catch (e) {
      _logDebug('[BLOOM_WARN][INIT] Reminder schedule skipped: $e');
    }
    if (!mounted) return;

    // Run connectivity probe in the background so offline startup is instant
    // (never stalls 2-3 seconds on the Splash Screen when offline).
    if (!widget.bypassAuthForTest) {
      unawaited(
        _appState.checkConnectivity(syncIfOnline: true).catchError((_) => false),
      );
    }

    _updateSplash(
      1.0,
      _appState.tr('Ready to bloom!', 'Handa nang mag-review!'),
    );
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
      _appState.refreshNotificationPermissionAndSync();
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
          scrollBehavior: const _BloomDragScrollBehavior(),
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

/// Enables pull-to-refresh and smooth drag scrolling across touch, mouse,
/// and trackpad devices (phones + Chrome Web).
class _BloomDragScrollBehavior extends MaterialScrollBehavior {
  const _BloomDragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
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
  final List<int> _tabHistory = [];
  DateTime? _lastBackPressedAt;
  DateTime? _lastRoutePushAt;
  bool _resumeDraftPromptShown = false;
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Do not interrupt the one-shot Home Core Feature Tour with dialogs
      if (!widget.appState.showHomeFeatureTour) {
        final resumed = await _maybePromptResumeQuizDraft();
        if (!resumed && mounted) {
          await _maybeRequestNotificationApproval();
        }
      }
    });
  }

  String _formatDraftRemaining(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final hours = safe ~/ 3600;
    final mins = ((safe % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (safe % 60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mins:$secs left' : '$mins:$secs left';
  }

  /// If the learner closed or background-killed the app mid-quiz or mock exam,
  /// offers a clean one-shot prompt on reopen to continue where they left off.
  Future<bool> _maybePromptResumeQuizDraft() async {
    if (!mounted || _resumeDraftPromptShown) return false;
    final draft = widget.appState.inProgressDraft;
    if (draft == null) return false;

    final qs = widget.appState.questionsByIds(draft.questionIds);
    if (qs.isEmpty) {
      widget.appState.clearQuizDraft();
      return false;
    }

    _resumeDraftPromptShown = true;
    final cs = Theme.of(context).colorScheme;
    final reducedMotion = widget.appState.reducedMotion;
    final modeLabel = switch (draft.mode) {
      QuizMode.mockExam => 'Mock Exam',
      QuizMode.timedDrill => 'Timed Drill',
      QuizMode.practice => 'Practice Quiz',
    };
    final isTimed = draft.mode != QuizMode.practice;
    final answeredCount = draft.selectedAnswers.length;
    final totalCount = qs.length;

    final action = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Continue unfinished quiz',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      transitionBuilder: (ctx, anim, _, child) {
        if (reducedMotion) return child;
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      pageBuilder: (dialogContext, _, _) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: BloomSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: cs.surface,
              elevation: 8,
              borderRadius: BorderRadius.circular(BloomRadius.xl),
              child: Padding(
                padding: const EdgeInsets.all(BloomSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primaryContainer,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isTimed
                                ? Icons.timer_outlined
                                : Icons.quiz_outlined,
                            size: 22,
                            color: cs.secondary,
                          ),
                        ),
                        const SizedBox(width: BloomSpacing.md),
                        Expanded(
                          child: Text(
                            'UNFINISHED SESSION SAVED',
                            style: BloomTypography.labelSm(
                              color: cs.secondary,
                            ).copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    Text(
                      'Continue your $modeLabel?',
                      style: BloomTypography.headlineMd(color: cs.secondary),
                    ),
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      'Your progress on "${draft.title}" was automatically saved.',
                      style: BloomTypography.bodyMd(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: BloomSpacing.md,
                        vertical: BloomSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Text(
                        isTimed
                            ? '$answeredCount of $totalCount answered • ${_formatDraftRemaining(draft.remainingSeconds)}'
                            : '$answeredCount of $totalCount answered • Item ${draft.currentIndex + 1} of $totalCount',
                        style: BloomTypography.labelMd(color: cs.onSurface),
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(dialogContext, 'continue'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BloomColors.primary,
                          foregroundColor: BloomColors.onPrimary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(BloomRadius.md),
                          ),
                        ),
                        child: Text(
                          'Continue $modeLabel',
                          style: BloomTypography.labelLg(
                            color: BloomColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, 'discard'),
                            child: Text(
                              'Discard',
                              style: BloomTypography.labelLg(color: cs.error),
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, 'later'),
                            child: Text(
                              'Later',
                              style: BloomTypography.labelLg(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (!mounted) return false;
    if (action == 'continue') {
      _resumeDraft();
      return true;
    }
    if (action == 'discard') {
      widget.appState.clearQuizDraft();
    }
    return false;
  }

  /// Stage 8: After completing or skipping the 4-step feature spotlight tutorial,
  /// offers a gentle, non-pressuring Daily Study Reminder opt-in once.
  /// Never blocks dashboard access, never auto-enables other categories, and
  /// never prompts again once answered or dismissed.
  Future<void> _maybeRequestNotificationApproval() async {
    if (!mounted || widget.appState.notificationPromptShown) return;
    if (widget.appState.studyRemindersEnabled) {
      await widget.appState.markNotificationPromptShown();
      return;
    }

    final status = await widget.appState.refreshNotificationPermissionAndSync();
    // Skip on non-Android / unsupported platforms.
    if (status == NotificationPermissionStatus.unsupported || !mounted) return;

    await widget.appState.markNotificationPromptShown();
    if (!mounted) return;

    final cs = Theme.of(context).colorScheme;
    final reducedMotion = widget.appState.reducedMotion;
    final approve = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Study reminder prompt',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      transitionBuilder: (ctx, anim, _, child) {
        if (reducedMotion) return child;
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      pageBuilder: (dialogContext, _, _) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: BloomSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: cs.surface,
              elevation: 8,
              borderRadius: BorderRadius.circular(BloomRadius.xl),
              child: Padding(
                padding: const EdgeInsets.all(BloomSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primaryContainer,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.notifications_none_rounded,
                            size: 22,
                            color: cs.secondary,
                          ),
                        ),
                        const SizedBox(width: BloomSpacing.md),
                        Expanded(
                          child: Text(
                            'A LITTLE REMINDER GOES A LONG WAY',
                            style: BloomTypography.labelSm(
                              color: cs.secondary,
                            ).copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    Text(
                      "Would you like a gentle reminder when it's time for your daily review?",
                      style: BloomTypography.headlineMd(color: cs.secondary),
                    ),
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      'Stay consistent with your LET preparation through gentle study reminders that help you maintain your learning routine.',
                      style: BloomTypography.bodyMd(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      'You can change your reminder preferences or turn them off anytime in Settings.',
                      style: BloomTypography.bodyMd(
                        color: cs.onSurfaceVariant,
                      ).copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: BloomSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BloomColors.primary,
                          foregroundColor: BloomColors.onPrimary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(BloomRadius.md),
                          ),
                        ),
                        child: Text(
                          'Enable Reminder',
                          style: BloomTypography.labelLg(
                            color: BloomColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.xs),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          'Not Now',
                          style: BloomTypography.labelLg(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (approve != true || !mounted) return;

    final updated =
        await widget.appState.requestNotificationPermissionExplicitly();
    if (!mounted) return;

    if (updated.isGranted) {
      // Enable ONLY the Daily Study Reminder at the default 7:00 PM time.
      await widget.appState.setStudyRemindersEnabled(true);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Daily study reminder enabled for your preferred time (7:00 PM). You can adjust it anytime in Settings.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } else if (updated.requiresSystemSettings) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              'Notifications are turned off in Android Settings. You can enable reminders anytime in Settings.',
            ),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Open Settings',
              onPressed: () {
                HomeWidgetBridge.openNotificationSettings();
              },
            ),
          ),
        );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'No problem — you can enable daily study reminders anytime in Settings.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _selectTab(int index, {bool recordHistory = true}) {
    if (index == _tabIndex) return;
    // Soft-lock Bloom (2), Practice (3), and Progress (4) during Day 1 Checklist,
    // while giving users an instant 1-tap "Unlock All" right in the banner.
    if (widget.appState.showStarterChecklist && index >= 2) {
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            content: Row(
              children: [
                const Icon(
                  Icons.local_florist_rounded,
                  size: 18,
                  color: BloomColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.appState.tr(
                      'Finish your 2-step Day 1 Checklist on Home—or unlock all tabs now.',
                      'Tapusin ang 2-step Day 1 Checklist sa Home—o i-unlock lahat ngayon.',
                    ),
                    style: BloomTypography.bodyMd(
                      color: BloomColors.surface,
                    ).copyWith(fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    messenger.hideCurrentSnackBar();
                    widget.appState.skipStarterChecklist();
                    _selectTab(index, recordHistory: recordHistory);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: BloomColors.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                  ),
                  child: Text(
                    widget.appState.tr('Unlock All', 'I-unlock'),
                    style: BloomTypography.labelMd(
                      color: BloomColors.onPrimary,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      if (recordHistory) {
        if (_tabHistory.isEmpty || _tabHistory.last != _tabIndex) {
          _tabHistory.add(_tabIndex);
          if (_tabHistory.length > 12) {
            _tabHistory.removeAt(0);
          }
        }
      }
      _tabIndex = index;
      _visitedTabs.add(index);
    });
  }

  void _handleSystemBack() {
    // 1. If the 4-step Feature Spotlight Tour is open, dismiss it instead of exiting.
    if (widget.appState.showHomeFeatureTour && _tabIndex == 0) {
      widget.appState.dismissHomeFeatureTour();
      _maybeRequestNotificationApproval();
      return;
    }

    // 2. Step back naturally through the user's visited tab history.
    if (_tabHistory.isNotEmpty) {
      final previousTab = _tabHistory.removeLast();
      _selectTab(previousTab, recordHistory: false);
      return;
    }

    // 3. If not on Home, return to Home before exiting.
    if (_tabIndex != 0) {
      _selectTab(0, recordHistory: false);
      return;
    }

    // 4. On Home with no prior history: double-back within 2s to exit cleanly.
    final now = DateTime.now();
    if (_lastBackPressedAt != null &&
        now.difference(_lastBackPressedAt!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPressedAt = now;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            widget.appState.tr(
              'Press back again to exit',
              'Pindutin muli ang back para lumabas',
            ),
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openPracticeWithMode(QuizMode mode) {
    setState(() {
      if (_tabIndex != 3 &&
          (_tabHistory.isEmpty || _tabHistory.last != _tabIndex)) {
        _tabHistory.add(_tabIndex);
        if (_tabHistory.length > 12) {
          _tabHistory.removeAt(0);
        }
      }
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

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _handleSystemBack();
            }
          },
          child: Stack(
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
                          'Jump between structured LET reviewers, topic drills & timed mock exams, and your study profile anytime.',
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
          ),
        );
      },
    );
  }
}
