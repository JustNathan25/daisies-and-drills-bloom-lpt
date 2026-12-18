import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../services/connectivity_probe.dart';
import '../services/device_performance_service.dart';
import '../services/home_widget_bridge.dart';
import '../services/let_pathway_resolver.dart';
import '../services/lpt_study_algorithm.dart';
import '../services/supabase_sync_service.dart';

/// Single ChangeNotifier state store for Daisies&Drills: Bloom LPT.
/// Power in the background (offline-first persistence, deduplicated Supabase sync,
/// spaced repetition, First/Latest/Best attempt stats, personalized recommendations,
/// accessibility preferences), simplicity on the surface.
class BloomAppState extends ChangeNotifier {
  BloomAppState({
    SupabaseSyncService? syncService,
    DateTime Function()? nowProvider,
  })  : _sync = syncService ?? SupabaseSyncService(),
        _now = nowProvider ?? DateTime.now;

  static const String _storageKey = 'bloom_lpt_user_state_v2';
  static const String _cmsCacheKey = 'bloom_lpt_cms_cache_v1';
  static const String _completedSurveysKey = 'bloom_lpt_completed_surveys_v1';
  static const String _skippedChecklistsKey = 'bloom_lpt_skipped_checklists_v1';

  final SupabaseSyncService _sync;
  final DateTime Function() _now;

  bool _isLoaded = false;
  bool _onboardingCompleted = false;
  bool _pendingStarterWarmup = false;
  int _onboardingStage = 0; // 0=welcome,1=name,2=track,3=warmupIntro,4=exam,5=result,6=done
  int _warmupScoreCorrect = 0;
  int _warmupScoreTotal = 5;
  DiagnosticAssessmentRecord? _initialDiagnosticResult;
  bool _showHomeFeatureTour = false;
  String? _accountUserId;
  bool _isPreviewMode = false;
  bool _isVerifyLaterSession = false;
  String? _pendingVerificationEmail;
  bool _isSyncing = false;
  bool _syncQueuedAfterCurrent = false;
  Future<void>? _activeSyncFuture;
  bool _hasPendingSync = false;
  bool _isOffline = false;
  String? _lastSyncError;

  // Profile & PRC Track
  String _learnerName = '';
  LptLevel _level = LptLevel.secondary;
  String _major = 'English';
  DateTime? _targetExamDate;

  // New Account Survey Preferences (drive recommendation & spaced-repetition algorithm)
  String _educationCourse = 'BSED'; // BEED, BECED, BSNED, BSED, BPED, BCAED, BTLED, BTVTED, OTHER
  String _curriculumCode = ''; // current, old, notSure, or ''
  bool _pathwayNeedsClarification = false;
  String? _contentMajorTag; // Resolved LptContentBank majorTag (null when none/clarification needed)
  String _priorityFocus = 'balanced'; // genEd, profEd, specialization, balanced
  int _dailyQuestionGoal = 15; // 10, 15, 30, 50
  String _studyStyle = 'mixed'; // reviewers, drills, timed, mixed
  String _confidenceLevel = 'refreshing'; // starter, refreshing, boardReady

  // Streak & Drills
  int _streakDays = 0;
  int _bestStreakDays = 0;
  String? _lastStudyDateYmd;
  final Set<String> _studyDatesYmd = {};
  int _drillsCompleted = 0;

  // Learning & Quiz Data
  final Map<String, double> _moduleProgress = {};
  final Map<String, double> _moduleScrollOffsets = {};
  String? _lastOpenedModuleId;
  final Set<String> _savedModuleIds = {};
  final Set<String> _bookmarkedIds = {};
  final Set<String> _incorrectIds = {};
  final Map<String, String> _nextReviewAtIso = {};
  final Map<String, QuestionMemoryState> _memoryStates = {};
  final Set<String> _dirtyQuestionStateIds = {};
  bool _sm2CloudMigrated = false;
  bool _pendingCloudReset = false;
  final Map<LptSubject, String> _lastSubjectPracticeIso = {};
  final List<QuizSessionRecord> _sessions = [];
  final Map<String, QuizAttemptStats> _attemptStats = {};
  final Map<LptSubject, int> _subjectCorrect = {};
  final Map<LptSubject, int> _subjectAttempted = {};
  final List<LptQuestion> _remoteCmsQuestions = [];
  InProgressQuizDraft? _inProgressDraft;

  // Memoized content lists & O(1) question index
  List<StudyModule>? _cachedModules;
  List<LptQuestion>? _cachedAllQuestions;
  Map<String, LptQuestion>? _cachedQuestionsById;
  LptLevel? _qCacheLevel;
  String? _qCacheMajor;
  bool? _qCachePreview;
  int _remoteCmsVersion = 0;
  int _qCacheRemoteVersion = -1;
  Timer? _saveDebounceTimer;
  bool _hasPendingLocalSave = false;
  bool _isDisposed = false;
  StreamSubscription<AuthState>? _authSub;
  RealtimeChannel? _activeSessionChannel;
  Timer? _offlineReconnectTimer;
  String? _localDeviceSessionId;
  String? _sessionDisplacedNotice;
  bool _claimingDeviceSession = false;
  bool _manualAuthInFlight = false;
  Future<void>? _activeClaimFuture;

  String? get sessionDisplacedNotice => _sessionDisplacedNotice;
  String? get localDeviceSessionId => _localDeviceSessionId;

  void clearSessionDisplacedNotice() {
    if (_sessionDisplacedNotice == null) return;
    _sessionDisplacedNotice = null;
    notifyListeners();
  }

  static String _generateDeviceSessionId() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  void _ensureActiveSessionListener() {
    if (_activeSessionChannel != null || !_sync.isSignedIn || _isPreviewMode) {
      return;
    }
    _activeSessionChannel = _sync.subscribeToActiveSessionChanges(
      onSessionChanged: (remoteSessionId) {
        if (_isDisposed || _claimingDeviceSession) return;
        if (_localDeviceSessionId != null &&
            remoteSessionId != _localDeviceSessionId) {
          unawaited(signOut(displaced: true));
        }
      },
    );
  }

  void _teardownActiveSessionListener() {
    final ch = _activeSessionChannel;
    _activeSessionChannel = null;
    if (ch != null) {
      unawaited(_sync.unsubscribeChannel(ch));
    }
  }

  /// Claims this device as the sole active device for the signed-in account,
  /// revoking other devices' sessions and updating `user_profiles.active_session_id`.
  /// Deduplicated so concurrent auth callbacks never generate competing tokens.
  Future<void> _claimLocalDeviceSession() async {
    if (!_sync.isSignedIn || _isPreviewMode) return;
    if (_activeClaimFuture != null) {
      return _activeClaimFuture!;
    }
    final completer = Completer<void>();
    _activeClaimFuture = completer.future;
    _claimingDeviceSession = true;
    try {
      _localDeviceSessionId = _generateDeviceSessionId();
      _sessionDisplacedNotice = null;
      await _saveToStorage();
      await _sync.claimSingleDeviceSession(_localDeviceSessionId!);
      _ensureActiveSessionListener();
      completer.complete();
    } catch (e, st) {
      completer.completeError(e, st);
      rethrow;
    } finally {
      _claimingDeviceSession = false;
      _activeClaimFuture = null;
    }
  }

  /// Verifies that this device is still the sole active session for the account.
  /// Returns `false` (and signs out locally with a notice) if another device
  /// has logged into this account; returns `true` if valid or offline.
  Future<bool> verifySingleDeviceSession({String? knownRemoteSessionId}) async {
    if (!_sync.isSignedIn || _isPreviewMode || _claimingDeviceSession) {
      return true;
    }
    final remote = knownRemoteSessionId ?? await _sync.fetchActiveSessionId();
    if (_isDisposed || !_sync.isSignedIn) return false;
    if (remote == null || remote.isEmpty) {
      // Upgraded or first-time session with no token recorded yet — claim it.
      if (_localDeviceSessionId == null) {
        await _claimLocalDeviceSession();
      } else {
        unawaited(_sync.claimSingleDeviceSession(_localDeviceSessionId!));
      }
      return true;
    }
    if (_localDeviceSessionId == null || remote != _localDeviceSessionId) {
      await signOut(displaced: true);
      return false;
    }
    _ensureActiveSessionListener();
    return true;
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    _cachedModules = null;
    super.notifyListeners();
  }

  void _ensureAuthListener() {
    if (_authSub != null) return;
    final stream = _sync.authStateChanges;
    if (stream == null) return;
    _authSub = stream.listen((authState) {
      if (_isDisposed) return;
      if (authState.event == AuthChangeEvent.signedIn) {
        // When signInWithEmail or verifySignupCode is actively running, let it
        // claim the single-device session and sync in strict sequential order.
        if (_manualAuthInFlight) return;
        final uid = _sync.userId;
        final switchedAccount = uid != null && uid != _accountUserId;
        if (switchedAccount) {
          _clearAccountLocalState();
          _accountUserId = uid;
        }
        _isPreviewMode = false;
        _isVerifyLaterSession = false;
        _pendingVerificationEmail = null;
        _sessionDisplacedNotice = null;
        if (_learnerName.trim().isEmpty && _sync.userFullName != null) {
          _learnerName = _sync.userFullName!;
        }
        notifyListeners();
        if (switchedAccount || _localDeviceSessionId == null) {
          unawaited(
            _claimLocalDeviceSession().then((_) => syncWithCloud()),
          );
        } else {
          _ensureActiveSessionListener();
          unawaited(syncWithCloud());
        }
      } else if (authState.event == AuthChangeEvent.signedOut) {
        _teardownActiveSessionListener();
        _localDeviceSessionId = null;
        _isPreviewMode = false;
        _isVerifyLaterSession = false;
        _pendingVerificationEmail = null;
        _accountUserId = null;
        _clearAccountLocalState();
        unawaited(_saveToStorage());
        notifyListeners();
      }
    });
  }

  void _syncOfflineReconnectTimer() {
    if (_isOffline && !_isDisposed && !_isPreviewMode) {
      _offlineReconnectTimer ??= Timer.periodic(
        const Duration(seconds: 15),
        (_) {
          if (_isDisposed || !_isOffline) {
            _offlineReconnectTimer?.cancel();
            _offlineReconnectTimer = null;
            return;
          }
          unawaited(checkConnectivity());
        },
      );
    } else {
      _offlineReconnectTimer?.cancel();
      _offlineReconnectTimer = null;
    }
  }

  /// Lightweight reachability check for the Home Dashboard offline banner.
  Future<bool> checkConnectivity({bool syncIfOnline = true}) async {
    if (_isPreviewMode) return true;
    final online = await hasInternetReachability();
    if (_isDisposed) return online;
    final wasOffline = _isOffline;
    _isOffline = !online;
    _syncOfflineReconnectTimer();
    if (wasOffline != _isOffline) {
      notifyListeners();
    }
    if (online && _sync.isSignedIn) {
      final active = await _sync.verifyActiveAccount();
      if (!active && !_isDisposed) {
        await signOut();
        return online;
      }
      final soleDevice = await verifySingleDeviceSession();
      if (!soleDevice || _isDisposed) {
        return online;
      }
    }
    if (online && syncIfOnline && _sync.isSignedIn && hasPendingSync) {
      unawaited(syncWithCloud());
    }
    return online;
  }

  @visibleForTesting
  void setOfflineForTest(bool offline) {
    if (_isOffline == offline) return;
    _isOffline = offline;
    notifyListeners();
  }

  /// Releases memoized runtime lists when the OS signals low RAM pressure.
  /// Lists rebuild lazily on next access with zero state loss.
  void trimRuntimeCaches() {
    _cachedModules = null;
    _cachedAllQuestions = null;
    _cachedQuestionsById = null;
  }

  /// Coalesces rapid background SharedPreferences writes on low-RAM CPUs.
  void _scheduleSaveToStorage() {
    _hasPendingLocalSave = true;
    _saveDebounceTimer?.cancel();
    final delayMs = DevicePerformanceService.profile.storageDebounceMs;
    _saveDebounceTimer = Timer(Duration(milliseconds: delayMs), () {
      _hasPendingLocalSave = false;
      unawaited(_saveToStorage());
    });
  }

  /// Immediately persists any debounced write (called on app pause/background).
  Future<void> flushPendingSave() async {
    if ((_saveDebounceTimer?.isActive ?? false) || _hasPendingLocalSave) {
      _saveDebounceTimer?.cancel();
      _hasPendingLocalSave = false;
      await _saveToStorage();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _authSub?.cancel();
    _authSub = null;
    _offlineReconnectTimer?.cancel();
    _offlineReconnectTimer = null;
    _teardownActiveSessionListener();
    if (_saveDebounceTimer?.isActive ?? false) {
      _saveDebounceTimer?.cancel();
      unawaited(_saveToStorage());
    }
    super.dispose();
  }

  // Accessibility & Comfort Preferences
  bool _isDarkMode = false;
  double _textScale = 1.0; // 0.9 = Small, 1.0 = Normal, 1.15 = Large
  bool _reducedMotion = false;
  String _languageCode = 'en'; // 'en' or 'fil'
  bool _studyRemindersEnabled = false;
  int _studyReminderHour = 19; // 7:00 PM default
  int _studyReminderMinute = 0;
  bool _defaultInstantFeedback = true;
  bool _notificationPromptShown = false;
  bool _starterChecklistSkipped = false;
  NotificationPermissionStatus _notificationPermissionStatus =
      NotificationPermissionStatus.unsupported;
  String? _profilePhotoPath;
  String? _coverPhotoPath;
  String _profileBio = '';
  final List<String> _featuredMilestoneIds = [];
  final List<ProfileActivityPost> _profilePosts = [];
  final Map<String, String> _moduleNotes = {};

  // Home Screen Widget Preferences
  String _widgetSubjectFilter = 'adaptive'; // adaptive, genEd, profEd, specialization
  bool _widgetShowStreak = true;
  bool _widgetDarkTheme = false;
  int _widgetRefreshHours = 24; // 6, 12, or 24
  int _widgetQuestionOffset = 0;

  // Getters
  bool get isLoaded => _isLoaded;
  bool get onboardingCompleted => _onboardingCompleted;
  bool get pendingStarterWarmup => _pendingStarterWarmup;
  bool get hasOpenedAnyLesson =>
      _moduleProgress.values.any((v) => v > 0) ||
      (_lastOpenedModuleId != null && _lastOpenedModuleId!.isNotEmpty);
  bool get hasCompletedStarterDrill => _drillsCompleted > 0;
  bool get isStarterChecklistComplete =>
      hasOpenedAnyLesson && hasCompletedStarterDrill;
  bool get showStarterChecklist =>
      !_starterChecklistSkipped && !isStarterChecklistComplete;

  Future<void> skipStarterChecklist() async {
    if (_starterChecklistSkipped) return;
    _starterChecklistSkipped = true;
    notifyListeners();
    await _saveToStorage();
    await _markChecklistSkippedLocally(
      uid: _sync.userId ?? _accountUserId,
      email: _sync.userEmail ?? _pendingVerificationEmail,
    );
    if (_sync.isSignedIn && !_isPreviewMode) {
      try {
        await _upsertCurrentProfile();
      } catch (e) {
        _markSyncFailed(e);
      }
    }
  }

  /// Messenger-style pull-to-refresh helper used across Home, Learn, Practice,
  /// Progress, and Profile: checks connectivity, syncs cloud state if online,
  /// and refreshes UI smoothly.
  Future<void> pullToRefresh() async {
    final started = DateTime.now();
    try {
      await checkConnectivity(syncIfOnline: true);
    } catch (_) {
      // Keep cached offline state gracefully
    }
    notifyListeners();
    final elapsedMs = DateTime.now().difference(started).inMilliseconds;
    if (elapsedMs < 320) {
      await Future<void>.delayed(Duration(milliseconds: 320 - elapsedMs));
    }
  }
  int get onboardingStage => _onboardingStage;
  int get warmupScoreCorrect => _warmupScoreCorrect;
  int get warmupScoreTotal => _warmupScoreTotal;
  DiagnosticAssessmentRecord? get initialDiagnosticResult =>
      _initialDiagnosticResult;

  /// Persists the completed Stage 4 Initial Diagnostic Assessment offline-first
  /// and advances the onboarding checkpoint to Stage 5 (Diagnostic Results).
  Future<void> saveInitialDiagnosticResult(
    DiagnosticAssessmentRecord record,
  ) async {
    _initialDiagnosticResult = record;
    _warmupScoreCorrect = record.correctCount;
    _warmupScoreTotal = record.totalItems;
    _onboardingStage = 5;
    notifyListeners();
    await _saveToStorage();
  }
  bool get showHomeFeatureTour => _showHomeFeatureTour;

  bool consumePendingStarterWarmup() {
    if (!_pendingStarterWarmup) return false;
    _pendingStarterWarmup = false;
    return true;
  }

  void dismissHomeFeatureTour() {
    if (!_showHomeFeatureTour) return;
    _showHomeFeatureTour = false;
    notifyListeners();
  }

  /// Persists the exact onboarding step so closing/refreshing the app resumes
  /// cleanly where the user left off (and re-introduces the warm-up if they
  /// exited mid-exam).
  Future<void> saveOnboardingCheckpoint({
    required int stage,
    String? learnerName,
    LptLevel? level,
    String? major,
    String? educationCourse,
    String? curriculumCode,
    bool? pathwayNeedsClarification,
    String? contentMajorTag,
    bool updateContentMajorTag = false,
    int? warmupCorrect,
    int? warmupTotal,
  }) async {
    _onboardingStage = stage.clamp(0, 6);
    if (learnerName != null && learnerName.trim().isNotEmpty) {
      _learnerName = learnerName.trim();
    }
    if (level != null) _level = level;
    if (major != null && major.isNotEmpty) _major = major;
    if (educationCourse != null && educationCourse.isNotEmpty) {
      _educationCourse = educationCourse;
    }
    if (curriculumCode != null) _curriculumCode = curriculumCode;
    if (pathwayNeedsClarification != null) {
      _pathwayNeedsClarification = pathwayNeedsClarification;
    }
    if (updateContentMajorTag) {
      _contentMajorTag = contentMajorTag;
    }
    if (warmupCorrect != null) _warmupScoreCorrect = warmupCorrect;
    if (warmupTotal != null) _warmupScoreTotal = warmupTotal;
    notifyListeners();
    await _saveToStorage();
  }

  /// Applies a confirmed [LetExamPathwayAssignment] from the centralized
  /// PRC Resolution No. 2053(A), s. 2025 pathway resolver.
  Future<void> applyExamPathway(
    LetExamPathwayAssignment assignment, {
    int stage = 3,
  }) async {
    _inProgressDraft = null;
    await saveOnboardingCheckpoint(
      stage: stage,
      level: assignment.level,
      major: assignment.majorForProfile,
      educationCourse: assignment.educationCourse,
      curriculumCode: assignment.curriculum?.storageCode ?? '',
      pathwayNeedsClarification: assignment.needsClarification,
      contentMajorTag: assignment.contentMajorTag,
      updateContentMajorTag: true,
    );
  }

  /// Marks onboarding permanently complete (both locally and in Supabase) and
  /// enables the one-shot darkened Home Feature Spotlight Tour for this session
  /// only (if the user quits during the tour, it will never reappear).
  Future<void> finishOnboardingIntoHomeTour() async {
    _onboardingStage = 6;
    _onboardingCompleted = true;
    _showHomeFeatureTour = true;
    _accountUserId = _sync.userId ?? _accountUserId;
    await _markSurveyCompletedLocally(
      uid: _accountUserId,
      email: _sync.userEmail ?? _pendingVerificationEmail,
    );
    notifyListeners();
    await _saveToStorage();
    if (_sync.isSignedIn && !_isPreviewMode) {
      try {
        await _upsertCurrentProfile();
      } catch (e) {
        _markSyncFailed(e);
      }
    }
  }
  bool get isPreviewMode => _isPreviewMode;
  bool get isVerifyLaterSession => _isVerifyLaterSession;
  String? get pendingVerificationEmail => _pendingVerificationEmail;
  bool get isSignedIn => _sync.isSignedIn;
  bool get isSyncing => _isSyncing;
  bool get isOffline => _isOffline;
  bool get hasPendingSync =>
      isSignedIn && (_hasPendingSync || _dirtyQuestionStateIds.isNotEmpty);
  bool get sm2CloudMigrated => _sm2CloudMigrated;
  Set<String> get dirtyQuestionStateIds =>
      Set.unmodifiable(_dirtyQuestionStateIds);
  String? get userEmail => _sync.userEmail;
  String? get lastSyncError => _lastSyncError;

  bool get isDarkMode => _isDarkMode;
  double get textScale => _textScale;
  bool get reducedMotion => _reducedMotion;
  String get languageCode => _languageCode;
  bool get isFilipino => _languageCode == 'fil';
  bool get studyRemindersEnabled => _studyRemindersEnabled;
  int get studyReminderHour => _studyReminderHour;
  int get studyReminderMinute => _studyReminderMinute;
  bool get defaultInstantFeedback => _defaultInstantFeedback;
  bool get notificationPromptShown => _notificationPromptShown;
  NotificationPermissionStatus get notificationPermissionStatus =>
      _notificationPermissionStatus;
  bool get isDailyReminderPausedBySystem =>
      _studyRemindersEnabled &&
      _notificationPermissionStatus != NotificationPermissionStatus.granted &&
      _notificationPermissionStatus != NotificationPermissionStatus.unsupported;
  String? get profilePhotoPath => _profilePhotoPath;
  String? get coverPhotoPath => _coverPhotoPath;
  String get profileBio => _profileBio;
  List<String> get featuredMilestoneIds =>
      List.unmodifiable(_featuredMilestoneIds);
  List<ProfileActivityPost> get profilePosts =>
      List.unmodifiable(_profilePosts);
  Map<String, String> get moduleNotes => Map.unmodifiable(_moduleNotes);
  int get savedNotesCount => _moduleNotes.length;
  String noteForModule(String moduleId) => _moduleNotes[moduleId] ?? '';

  Future<void> setModuleNote(String moduleId, String note) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      _moduleNotes.remove(moduleId);
    } else {
      _moduleNotes[moduleId] = trimmed;
    }
    notifyListeners();
    await _saveToStorage();
    _syncProfileInBackground();
  }
  String get widgetSubjectFilter => _widgetSubjectFilter;
  bool get widgetShowStreak => _widgetShowStreak;
  bool get widgetDarkTheme => _widgetDarkTheme;
  int get widgetRefreshHours => _widgetRefreshHours;

  LptSubject? get _widgetSubject {
    if (_widgetSubjectFilter == 'genEd') return LptSubject.genEd;
    if (_widgetSubjectFilter == 'profEd') return LptSubject.profEd;
    if (_widgetSubjectFilter == 'specialization' &&
        _level == LptLevel.secondary) {
      return LptSubject.specialization;
    }
    return null;
  }

  /// Active LPT question currently displayed on the phone's Home Screen Widget.
  LptQuestion get currentWidgetQuestion {
    final adaptive = buildAdaptiveDrill(subject: _widgetSubject, count: 12);
    final pool = adaptive.isNotEmpty ? adaptive : LptContentBank.questions;
    return pool[_widgetQuestionOffset % pool.length];
  }

  String get studyReminderTimeLabel {
    final hour12 = _studyReminderHour % 12 == 0 ? 12 : _studyReminderHour % 12;
    final min = _studyReminderMinute.toString().padLeft(2, '0');
    final period = _studyReminderHour >= 12 ? 'PM' : 'AM';
    return '$hour12:$min $period';
  }

  String get learnerName {
    final local = _learnerName.trim();
    if (local.isNotEmpty) return local;
    final registered = _sync.userFullName;
    if (registered != null && registered.isNotEmpty) return registered;
    return isFilipino ? 'Guro' : 'Future Teacher';
  }
  LptLevel get level => _level;
  String get major => _major;
  String get trackSummary => _level == LptLevel.elementary
      ? 'Elementary (BEEd)'
      : 'Secondary (BSEd) • $_major';

  DateTime? get targetExamDate => _targetExamDate;
  int? get daysUntilExam {
    final target = _targetExamDate;
    if (target == null) return null;
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(target.year, target.month, target.day);
    final diff = examDay.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  int get streakDays => _streakDays;
  int get bestStreakDays => _bestStreakDays;
  int get drillsCompleted => _drillsCompleted;
  int get dailyQuestionGoal => _dailyQuestionGoal;

  /// Number of questions answered today across completed sessions and widget drills.
  int get questionsAnsweredToday {
    final todayYmd = _formatYmd(_now());
    var sessionItems = 0;
    for (final s in _sessions) {
      final dt = DateTime.tryParse(s.timestampIso)?.toLocal();
      if (dt != null && _formatYmd(dt) == todayYmd) {
        sessionItems += s.totalItems;
      }
    }
    var memoryItemsToday = 0;
    for (final mem in _memoryStates.values) {
      final dt = DateTime.tryParse(mem.lastAttemptIso ?? '')?.toLocal();
      if (dt != null && _formatYmd(dt) == todayYmd) {
        memoryItemsToday++;
      }
    }
    return sessionItems > memoryItemsToday ? sessionItems : memoryItemsToday;
  }

  double get dailyGoalProgress {
    if (_dailyQuestionGoal <= 0) return 0.0;
    return (questionsAnsweredToday / _dailyQuestionGoal).clamp(0.0, 1.0);
  }

  bool get isDailyGoalMet =>
      _dailyQuestionGoal > 0 && questionsAnsweredToday >= _dailyQuestionGoal;

  /// Finds the best matching study reviewer module for a given question
  /// (exact PRC TOS sub-category first, then subject fallback).
  StudyModule? findMatchingModule(LptQuestion question) {
    final activeMods = modules;
    if (activeMods.isEmpty) return null;
    final targetSub = question.subCategory.trim().toLowerCase();
    for (final m in activeMods) {
      if (m.subCategory.trim().toLowerCase() == targetSub) {
        return m;
      }
    }
    for (final m in activeMods) {
      if (m.subject == question.subject) {
        return m;
      }
    }
    return null;
  }

  /// Builds a custom filtered drill combining Subject, Status, Difficulty, and Length.
  List<LptQuestion> buildCustomDrill({
    LptSubject? subject,
    String statusFilter = 'all',
    QuestionDifficulty? difficulty,
    int? limit,
  }) {
    final base = subject == null
        ? allQuestions
        : questionsForSubject(subject);
    final filtered = base.where((q) {
      switch (statusFilter) {
        case 'unseen':
          if (_memoryStates.containsKey(q.id)) return false;
          break;
        case 'missed':
          if (!_incorrectIds.contains(q.id)) return false;
          break;
        case 'bookmarked':
          if (!_bookmarkedIds.contains(q.id)) return false;
          break;
      }
      if (difficulty != null && q.difficulty != difficulty) {
        return false;
      }
      return true;
    }).toList();

    if (limit != null && limit > 0 && filtered.length > limit) {
      filtered.shuffle();
      return filtered.take(limit).toList(growable: false);
    }
    return filtered;
  }

  /// Submits a question quality report to Supabase (gracefully falls back offline).
  Future<bool> submitQuestionReport({
    required String questionId,
    required String reason,
    String? details,
  }) async {
    try {
      return await _sync.submitQuestionReport(
        questionId: questionId,
        reason: reason,
        details: details,
      );
    } catch (_) {
      return false;
    }
  }

  /// Fetches the live total registered learner count for the Auth hero pill.
  Future<int?> fetchTotalLearnerCount() => _sync.fetchTotalLearnerCount();
  String get educationCourse => _educationCourse;
  String get curriculumCode => _curriculumCode;
  bool get pathwayNeedsClarification => _pathwayNeedsClarification;

  /// Canonical PRC 2026–2027 specialization tag across all 17 isolated
  /// Supabase `lpt_questions.major_tag` pathways (including BECEd, BSNEd,
  /// BPEd, BCAEd, BTLEd strands, BTVTEd, and BSEd majors).
  /// Returns `null` for BEEd Generalist or pathways awaiting clarification.
  String? get cmsMajorTag {
    if (_pathwayNeedsClarification) return null;
    final trimmed = _major.trim();
    if (trimmed.isEmpty ||
        trimmed == 'Generalist' ||
        trimmed == 'Pending Clarification' ||
        trimmed == 'No Specialization / Other') {
      return null;
    }
    if (_level == LptLevel.elementary) {
      return (trimmed == 'Early Childhood Education' ||
              trimmed == 'Special Needs Education')
          ? trimmed
          : null;
    }
    if (LptContentBank.allSecondarySpecializations.contains(trimmed)) {
      return trimmed;
    }
    return null;
  }

  /// Effective `LptContentBank` majorTag for bundled offline specialization
  /// fallback when dedicated CMS items for [cmsMajorTag] are not yet published.
  /// Returns `null` when no specialization bank applies (e.g., Elementary Generalist
  /// or pathways awaiting clarification — never falls back to `English`).
  String? get contentMajorTag {
    if (_pathwayNeedsClarification) return null;
    if (_level == LptLevel.elementary) {
      // Allow BECEd / BSNEd / BEEd Old ECE-SNE dedicated lessons & CMS items
      return cmsMajorTag;
    }
    if (_contentMajorTag != null && _contentMajorTag!.isNotEmpty) {
      return _contentMajorTag;
    }
    if (LptContentBank.secondaryMajors.contains(_major)) {
      return _major;
    }
    return cmsMajorTag;
  }
  String get priorityFocus => _priorityFocus;
  String get studyStyle => _studyStyle;
  String get confidenceLevel => _confidenceLevel;
  ExamStudyPhase get studyPhase =>
      LptStudyAlgorithm.resolveStudyPhase(daysUntilExam);
  QuestionMemoryState? memoryStateFor(String questionId) =>
      _memoryStates[questionId];
  InProgressQuizDraft? get inProgressDraft => _inProgressDraft;

  /// Recommended drill length derived from the learner's daily pace survey answer.
  int get recommendedDrillCount {
    if (_dailyQuestionGoal <= 10) return 5;
    if (_dailyQuestionGoal <= 15) return 10;
    if (_dailyQuestionGoal <= 30) return 15;
    return 20;
  }

  /// Priority subject chosen during the New Account Survey (null if Balanced Mix).
  LptSubject? get preferredSubject {
    switch (_priorityFocus) {
      case 'genEd':
        return LptSubject.genEd;
      case 'profEd':
        return LptSubject.profEd;
      case 'specialization':
        return _level == LptLevel.secondary
            ? LptSubject.specialization
            : LptSubject.profEd;
      default:
        return null;
    }
  }

  /// Helper for English / Filipino localized UI strings.
  String tr(String en, String fil) => isFilipino ? fil : en;

  String _formatYmd(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  DateTime? _parseYmd(String? ymd) {
    if (ymd == null) return null;
    final parts = ymd.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  bool get studiedToday => _lastStudyDateYmd == _formatYmd(_now());

  List<({String dayLetter, String ymd, bool completed, bool isToday})>
      get last7DaysActivity {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final date = today.subtract(Duration(days: 6 - i));
      final ymd = _formatYmd(date);
      return (
        dayLetter: letters[date.weekday - 1],
        ymd: ymd,
        completed: _studyDatesYmd.contains(ymd),
        isToday: i == 6,
      );
    });
  }

  List<LptSubject> get activeSubjects {
    if (_level == LptLevel.elementary && cmsMajorTag != null) {
      return const [
        LptSubject.genEd,
        LptSubject.profEd,
        LptSubject.specialization,
      ];
    }
    return _level.activeSubjects;
  }

  List<StudyModule> get modules {
    final cached = _cachedModules;
    if (cached != null) return cached;
    final active = activeSubjects.toSet();
    final exactMajorTag = cmsMajorTag;
    final fallbackMajorTag = contentMajorTag;
    final filtered = LptContentBank.modules
        .where(
          (m) =>
              active.contains(m.subject) &&
              (m.majorTag == null ||
                  (exactMajorTag != null && m.majorTag == exactMajorTag) ||
                  (fallbackMajorTag != null && m.majorTag == fallbackMajorTag)),
        )
        .map(
          (m) => m.copyWith(
            progress: _moduleProgress[m.id] ?? 0.0,
            isSaved: _savedModuleIds.contains(m.id),
          ),
        )
        .toList(growable: false);
    // In limited preview mode, expose 3 sample modules so users can explore freely
    return _cachedModules =
        _isPreviewMode ? filtered.take(3).toList(growable: false) : filtered;
  }

  List<LptQuestion> get allQuestions {
    final exactMajorTag = cmsMajorTag;
    final fallbackMajorTag = contentMajorTag;
    final cacheKeyMajor = '${exactMajorTag ?? ''}|${fallbackMajorTag ?? ''}';
    final cached = _cachedAllQuestions;
    if (cached != null &&
        _qCacheLevel == _level &&
        _qCacheMajor == cacheKeyMajor &&
        _qCachePreview == _isPreviewMode &&
        _qCacheRemoteVersion == _remoteCmsVersion) {
      return cached;
    }
    final active = activeSubjects.toSet();
    final publishedCms = _remoteCmsQuestions
        .where((q) => q.reviewStatus == QuestionReviewStatus.published)
        .toList(growable: false);
    final hasDedicatedPublishedSpec = exactMajorTag != null &&
        publishedCms.any(
          (q) =>
              q.subject == LptSubject.specialization &&
              q.majorTag == exactMajorTag,
        );
    // Merge bundled offline bank with any published remote CMS questions (deduped by id)
    final merged = <String, LptQuestion>{
      for (final q in LptContentBank.questions) q.id: q,
      for (final q in publishedCms) q.id: q,
    };
    final filtered = merged.values.where((q) {
      if (!active.contains(q.subject)) return false;
      if (q.majorTag == null) return true;
      // When dedicated published CMS items exist for this exact 17-pathway
      // specialization, enforce strict pathway isolation (never mix bundled
      // generic MAPEH/TLE fallback items with BPEd/BCAEd/BTLEd/BTVTEd).
      if (hasDedicatedPublishedSpec) {
        return q.majorTag == exactMajorTag;
      }
      return (exactMajorTag != null && q.majorTag == exactMajorTag) ||
          (fallbackMajorTag != null && q.majorTag == fallbackMajorTag);
    }).toList(growable: false);
    final result =
        _isPreviewMode ? filtered.take(5).toList(growable: false) : filtered;
    _qCacheLevel = _level;
    _qCacheMajor = cacheKeyMajor;
    _qCachePreview = _isPreviewMode;
    _qCacheRemoteVersion = _remoteCmsVersion;
    _cachedAllQuestions = result;
    _cachedQuestionsById = {for (final q in result) q.id: q};
    return result;
  }

  Map<String, LptQuestion> get _questionsById {
    allQuestions; // ensures cache is valid & populated
    return _cachedQuestionsById ?? const {};
  }

  List<String> subCategoriesFor(LptSubject? subject) {
    final pool = subject == null ? allQuestions : questionsForSubject(subject);
    final seen = <String>{};
    final result = <String>[];
    for (final q in pool) {
      if (seen.add(q.subCategory)) {
        result.add(q.subCategory);
      }
    }
    return result;
  }

  List<LptQuestion> questionsForSubCategory(String subCategory) =>
      allQuestions.where((q) => q.subCategory == subCategory).toList();

  List<LptQuestion> questionsForSubject(LptSubject? subject) {
    final pool = subject == null
        ? List<LptQuestion>.from(allQuestions)
        : allQuestions.where((q) => q.subject == subject).toList();
    // Adaptive difficulty ordering driven by the New Account Survey confidence level
    if (_confidenceLevel == 'starter') {
      pool.sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
    } else if (_confidenceLevel == 'boardReady') {
      pool.sort((a, b) => b.difficulty.index.compareTo(a.difficulty.index));
    }
    return pool;
  }

  List<LptQuestion> questionsByIds(List<String> ids) {
    final map = _questionsById;
    return ids.map((id) => map[id]).whereType<LptQuestion>().toList();
  }

  /// Resolves questions by ID across the full bundled + cached bank (used for
  /// reviewing missed items from the Initial Diagnostic Assessment).
  List<LptQuestion> questionsByIdsAnyPool(List<String> ids) {
    final map = <String, LptQuestion>{
      for (final q in LptContentBank.questions) q.id: q,
      for (final q in _remoteCmsQuestions) q.id: q,
    };
    return ids.map((id) => map[id]).whereType<LptQuestion>().toList();
  }

  List<QuizSessionRecord> get recentSessions => List.unmodifiable(_sessions);

  QuizAttemptStats? attemptStatsFor(String quizKey) => _attemptStats[quizKey];

  /// Review coverage percentage across available study modules.
  int get reviewCoveragePercent {
    final list = modules;
    if (list.isEmpty) return 0;
    final sum = list.fold<double>(0.0, (acc, m) => acc + m.progress);
    return ((sum / list.length) * 100).round().clamp(0, 100);
  }

  int? get mockExamPerformance {
    final mocks = _sessions.where((s) => s.mode == QuizMode.mockExam).toList();
    if (mocks.isEmpty) return null;
    final sum = mocks.fold<int>(0, (acc, s) => acc + s.scorePercent);
    return (sum / mocks.length).round();
  }

  int? get averagePracticeAccuracy {
    if (_sessions.isEmpty) return null;
    final sum = _sessions.fold<int>(0, (acc, s) => acc + s.scorePercent);
    return (sum / _sessions.length).round();
  }

  int attemptsFor(LptSubject subject) => _subjectAttempted[subject] ?? 0;

  /// Reliable subject performance requires at least 5 answered items;
  /// still returns the raw % while `hasReliableSample(subject)` flags small samples.
  int? masteryFor(LptSubject subject) {
    final attempted = _subjectAttempted[subject] ?? 0;
    if (attempted == 0) return null;
    final correct = _subjectCorrect[subject] ?? 0;
    return ((correct / attempted) * 100).round().clamp(0, 100);
  }

  bool hasReliableSample(LptSubject subject) => attemptsFor(subject) >= 5;

  /// PRC-weighted practice performance (clearly labeled as Practice Accuracy,
  /// NOT an official PRC passing guarantee).
  int get overallPracticePerformance {
    double weightedSum = 0;
    double weightUsed = 0;
    for (final subject in activeSubjects) {
      final score = masteryFor(subject);
      if (score != null) {
        final w = _level.weightFor(subject);
        weightedSum += score * w;
        weightUsed += w;
      }
    }
    if (weightUsed == 0) return 0;
    return (weightedSum / weightUsed).round();
  }

  bool get hasSubjectBelowFifty {
    for (final subject in activeSubjects) {
      final score = masteryFor(subject);
      if (score != null && hasReliableSample(subject) && score < 50) {
        return true;
      }
    }
    return false;
  }

  int _daysSinceLastPracticed(LptSubject subject) {
    final iso = _lastSubjectPracticeIso[subject];
    if (iso == null) return 7;
    final dt = DateTime.tryParse(iso);
    if (dt == null) return 7;
    return _now().difference(dt).inDays.clamp(0, 30);
  }

  /// Highest-priority PRC subject based on Exam-Impact Priority Score
  /// (PRC Weight × Accuracy Gap × 50% Floor-Rule Boost × Recency × Survey Focus).
  LptSubject get weakestSubject {
    final ranked = LptStudyAlgorithm.rankSubjectsByPriority(
      level: _level,
      activeSubjects: activeSubjects,
      masteryFor: masteryFor,
      attemptsFor: attemptsFor,
      surveyPreferredSubject: preferredSubject,
      daysSinceLastPracticed: _daysSinceLastPracticed,
    );
    return ranked.isNotEmpty ? ranked.first : LptSubject.profEd;
  }

  /// Builds a personalized 40/40/20 adaptive drill from a subject (or full bank).
  List<LptQuestion> buildAdaptiveDrill({LptSubject? subject, int? count}) {
    final pool = questionsForSubject(subject);
    return buildAdaptiveDrillFromPool(
      pool,
      count: count ?? recommendedDrillCount,
    );
  }

  /// Builds a personalized 40/40/20 adaptive drill from any custom question pool.
  List<LptQuestion> buildAdaptiveDrillFromPool(
    List<LptQuestion> pool, {
    required int count,
  }) {
    return LptStudyAlgorithm.buildAdaptiveDrill(
      pool: pool,
      count: count,
      now: _now(),
      memoryStates: _memoryStates,
      incorrectIds: _incorrectIds,
      masteryFor: masteryFor,
      confidenceLevel: _confidenceLevel,
    );
  }

  StudyModule? moduleById(String? moduleId) {
    if (moduleId == null || moduleId.isEmpty) return null;
    for (final m in modules) {
      if (m.id == moduleId) return m;
    }
    return null;
  }

  double moduleScrollOffsetFor(String moduleId) =>
      _moduleScrollOffsets[moduleId] ?? 0.0;

  void saveModuleScrollOffset(String moduleId, double offset) {
    _moduleScrollOffsets[moduleId] = offset < 0 ? 0.0 : offset;
  }

  void markModuleOpened(String moduleId) {
    _lastOpenedModuleId = moduleId;
    if ((_moduleProgress[moduleId] ?? 0.0) == 0.0) {
      updateModuleProgress(moduleId, 0.35);
    } else {
      notifyListeners();
      _scheduleSaveToStorage();
    }
  }

  StudyModule? get unfinishedModule {
    // Prefer the most recently opened unfinished module first
    final recent = moduleById(_lastOpenedModuleId);
    if (recent != null && recent.progress > 0 && !recent.isCompleted) {
      return recent;
    }
    for (final m in modules) {
      if (m.progress > 0 && !m.isCompleted) return m;
    }
    return null;
  }

  StudyModule get continueReadingModule {
    final list = modules;
    return unfinishedModule ??
        list.firstWhere((m) => !m.isCompleted, orElse: () => list.first);
  }

  int get bookmarkedCount => bookmarkedQuestions.length;
  int get incorrectCount => incorrectQuestions.length;

  bool isBookmarked(String questionId) => _bookmarkedIds.contains(questionId);

  List<LptQuestion> get bookmarkedQuestions =>
      allQuestions.where((q) => _bookmarkedIds.contains(q.id)).toList();

  List<LptQuestion> get incorrectQuestions =>
      allQuestions.where((q) => _incorrectIds.contains(q.id)).toList();

  /// Spaced repetition: questions whose SM-2 scheduled review time has arrived.
  List<LptQuestion> get dueForSpacedReview {
    final now = _now();
    return allQuestions.where((q) {
      final mem = _memoryStates[q.id];
      if (mem != null) return mem.isDue(now);
      final iso = _nextReviewAtIso[q.id];
      if (iso == null) return false;
      final due = DateTime.tryParse(iso);
      return due != null && !due.isAfter(now);
    }).toList();
  }

  /// Personalized "What should I study today?" recommendation with clear reason.
  StudyRecommendation get dailyRecommendation {
    final missed = incorrectQuestions;
    if (missed.length >= 3) {
      return StudyRecommendation(
        type: RecommendationType.reviewMistakes,
        title: tr(
          'Review ${missed.length} Missed Questions',
          'Balikan ang ${missed.length} Maling Sagot',
        ),
        reason: tr(
          'Revisiting items you missed builds faster retention than new drills.',
          'Mas mabilis ang pagkatuto kapag binabalikan ang mga tanong na namali.',
        ),
        actionLabel: tr('Review Mistakes', 'Balikan Ngayon'),
        estimatedMinutes: (missed.length * 0.8).ceil().clamp(3, 15),
      );
    }

    final due = dueForSpacedReview;
    if (due.isNotEmpty) {
      return StudyRecommendation(
        type: RecommendationType.spacedRepetition,
        title: tr(
          'Spaced Review (${due.length} due)',
          'Spaced Review (${due.length} tanong)',
        ),
        reason: tr(
          'These items are due today to lock concepts into long-term memory.',
          'Nakatakdang balikan ngayon upang mas tumibay ang iyong memorya.',
        ),
        actionLabel: tr('Start Quick Review', 'Simulan ang Review'),
        estimatedMinutes: (due.length * 0.8).ceil().clamp(3, 10),
      );
    }

    final unfinished = unfinishedModule;
    if (unfinished != null) {
      return StudyRecommendation(
        type: RecommendationType.unfinishedModule,
        title: unfinished.title,
        reason: tr(
          'You are ${(unfinished.progress * 100).round()}% through this reviewer — finish it and take its short quiz.',
          'Nasa ${(unfinished.progress * 100).round()}% ka na rito — tapusin at subukan ang maikling quiz.',
        ),
        actionLabel: tr('Continue Reviewing', 'Ipagpatuloy ang Pagbasa'),
        estimatedMinutes: unfinished.readMinutes,
        moduleId: unfinished.id,
        subject: unfinished.subject,
      );
    }

    if (_drillsCompleted == 0 && _studyStyle == 'reviewers') {
      final preferred = preferredSubject;
      final targetModule = preferred != null
          ? modules.firstWhere(
              (m) => m.subject == preferred && !m.isCompleted,
              orElse: () => continueReadingModule,
            )
          : continueReadingModule;
      return StudyRecommendation(
        type: RecommendationType.unfinishedModule,
        title: targetModule.title,
        reason: tr(
          'Based on your study plan (Reviewers First), start with this high-yield PRC TOS guide.',
          'Batay sa iyong study plan (Reviewers First), simulan sa gabay na ito.',
        ),
        actionLabel: tr('Read Reviewer', 'Basahin Ngayon'),
        estimatedMinutes: targetModule.readMinutes,
        moduleId: targetModule.id,
        subject: targetModule.subject,
      );
    }

    if (_drillsCompleted > 0) {
      final weak = weakestSubject;
      final score = masteryFor(weak);
      return StudyRecommendation(
        type: RecommendationType.neglectedSubject,
        title: tr(
          'Focus on ${weak.shortLabel}',
          'Magpokus sa ${weak.shortLabel}',
        ),
        reason: score == null
            ? tr(
                'You haven’t practiced ${weak.fullLabel} yet — try a short $recommendedDrillCount-item session.',
                'Hindi mo pa nasusubukan ang ${weak.fullLabel} — magsimula sa $recommendedDrillCount tanong.',
              )
            : tr(
                '${weak.shortLabel} is currently your lowest practice area ($score%).',
                'Pinakamababa sa ngayon ang iyong accuracy sa ${weak.shortLabel} ($score%).',
              ),
        actionLabel: tr('Practice ${weak.shortLabel}', 'Mag-practice'),
        estimatedMinutes: (recommendedDrillCount * 0.6).ceil().clamp(4, 20),
        subject: weak,
      );
    }

    final preferred = preferredSubject;
    final count = recommendedDrillCount;
    final styleHint = _studyStyle == 'timed'
        ? tr('timed pace', 'may timer')
        : tr('instant explanations', 'agarang paliwanag');

    return StudyRecommendation(
      type: RecommendationType.quickStarter,
      title: preferred != null
          ? tr(
              '${preferred.shortLabel} $count-Item Starter Drill',
              '${preferred.shortLabel} $count-Item Starter Drill',
            )
          : tr(
              'Quick $count-Item Starter Drill',
              'Maikling $count-Item Starter Drill',
            ),
      reason: tr(
        'Tailored to your $_dailyQuestionGoal questions/day pace with $styleHint.',
        'Inihanda ayon sa iyong $_dailyQuestionGoal tanong/araw na target na may $styleHint.',
      ),
      actionLabel: tr('Start $count-Item Practice', 'Simulan ang Drill'),
      estimatedMinutes: (count * 0.6).ceil().clamp(4, 20),
      subject: preferred,
    );
  }

  /// Checks whether the learner missed a calendar day and resets an expired streak to 0.
  void reconcileStreakForToday() {
    if (_streakDays == 0 || _lastStudyDateYmd == null) return;
    final last = _parseYmd(_lastStudyDateYmd);
    if (last == null) return;
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    if (today.difference(last).inDays > 1) {
      _streakDays = 0;
      notifyListeners();
      _saveToStorage();
      _syncProfileInBackground();
    }
  }

  // Limited Local Preview Mode (explore before registering)
  void enterPreviewMode() {
    _isPreviewMode = true;
    _onboardingCompleted = true;
    notifyListeners();
  }

  void exitPreviewMode() {
    _isPreviewMode = false;
    notifyListeners();
  }

  // Accessibility & Comfort Setters
  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> setTextScale(double value) async {
    _textScale = value.clamp(0.85, 1.25);
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> setReducedMotion(bool value) async {
    _reducedMotion = value;
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> setLanguageCode(String code) async {
    _languageCode = code == 'fil' ? 'fil' : 'en';
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> setDefaultInstantFeedback(bool enabled) async {
    _defaultInstantFeedback = enabled;
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> setDailyQuestionGoal(int goal) async {
    final clamped = goal.clamp(5, 100);
    if (clamped == _dailyQuestionGoal) return;
    _dailyQuestionGoal = clamped;
    notifyListeners();
    await _saveToStorage();
    _syncProfileInBackground();
  }

  Future<void> setProfilePhotoPath(String? path) async {
    _profilePhotoPath = (path != null && path.trim().isNotEmpty) ? path : null;
    notifyListeners();
    await _saveToStorage();
    _syncProfileInBackground();
  }

  Future<void> setCoverPhotoPath(String? path) async {
    _coverPhotoPath = (path != null && path.trim().isNotEmpty) ? path : null;
    notifyListeners();
    await _saveToStorage();
    _syncProfileInBackground();
  }

  /// Saves a cropped profile or cover PNG: renders immediately via local data
  /// URI, uploads to Supabase Storage (`profile-media`) when signed in & online,
  /// and persists the lightweight public Storage URL to `user_profiles`.
  Future<void> saveCroppedProfileMedia({
    required Uint8List bytes,
    required bool isCover,
  }) async {
    if (bytes.isEmpty) return;
    final fallbackDataUri = 'data:image/png;base64,${base64Encode(bytes)}';
    if (isCover) {
      _coverPhotoPath = fallbackDataUri;
    } else {
      _profilePhotoPath = fallbackDataUri;
    }
    notifyListeners();
    await _saveToStorage();

    if (_sync.isSignedIn && !_isPreviewMode) {
      final uploadedUrl = await _sync.uploadProfileMedia(
        bytes: bytes,
        isCover: isCover,
      );
      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        if (isCover) {
          _coverPhotoPath = uploadedUrl;
        } else {
          _profilePhotoPath = uploadedUrl;
        }
        notifyListeners();
        await _saveToStorage();
      }
      _syncProfileInBackground();
    }
  }

  Future<void> setProfileBio(String bio) async {
    _profileBio = bio.trim();
    notifyListeners();
    await _saveToStorage();
    _syncProfileInBackground();
  }

  Future<void> setFeaturedMilestoneIds(List<String> ids) async {
    _featuredMilestoneIds
      ..clear()
      ..addAll(ids.toSet().take(3));
    notifyListeners();
    await _saveToStorage();
    _syncProfileInBackground();
  }

  Future<void> shareQuizResultToProfile(
    QuizAttemptResult result, {
    String caption = '',
  }) async {
    final now = _now();
    final post = ProfileActivityPost(
      id: 'post_${now.microsecondsSinceEpoch}',
      quizTitle: result.title,
      subtitle: result.subtitle,
      scorePercent: result.scorePercent,
      correctCount: result.correctCount,
      totalItems: result.totalItems,
      isTimedExam: result.mode.isTimed,
      createdAtIso: now.toIso8601String(),
      caption: caption.trim(),
    );
    _profilePosts.insert(0, post);
    if (_profilePosts.length > 30) {
      _profilePosts.removeRange(30, _profilePosts.length);
    }
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> addProfileActivityPost({
    required String quizTitle,
    required String subtitle,
    required int scorePercent,
    required int correctCount,
    required int totalItems,
    bool isTimedExam = false,
    String caption = '',
  }) async {
    final now = _now();
    final post = ProfileActivityPost(
      id: 'post_${now.microsecondsSinceEpoch}',
      quizTitle: quizTitle,
      subtitle: subtitle,
      scorePercent: scorePercent,
      correctCount: correctCount,
      totalItems: totalItems,
      isTimedExam: isTimedExam,
      createdAtIso: now.toIso8601String(),
      caption: caption.trim(),
    );
    _profilePosts.insert(0, post);
    if (_profilePosts.length > 30) {
      _profilePosts.removeRange(30, _profilePosts.length);
    }
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> deleteProfilePost(String postId) async {
    _profilePosts.removeWhere((p) => p.id == postId);
    notifyListeners();
    await _saveToStorage();
  }

  /// Refreshes OS notification permission status without requesting permission,
  /// then reconciles the native Daily Study Reminder alarm with the user's
  /// preserved preference:
  /// - If permission is granted and [studyRemindersEnabled] is true -> resumes/updates alarm.
  /// - If permission is revoked and [studyRemindersEnabled] is true -> cancels pending alarm
  ///   while preserving [studyRemindersEnabled] and preferred time.
  /// - If [studyRemindersEnabled] is false -> never schedules any reminder.
  Future<NotificationPermissionStatus>
      refreshNotificationPermissionAndSync() async {
    final status = await HomeWidgetBridge.getNotificationPermissionStatus();
    final changed = _notificationPermissionStatus != status;
    _notificationPermissionStatus = status;
    if (changed) notifyListeners();

    if (status == NotificationPermissionStatus.unsupported) {
      return status;
    }

    if (_studyRemindersEnabled) {
      if (status.isGranted) {
        await HomeWidgetBridge.scheduleDailyReminder(
          enabled: true,
          hour: _studyReminderHour,
          minute: _studyReminderMinute,
        );
      } else {
        await HomeWidgetBridge.scheduleDailyReminder(
          enabled: false,
          hour: _studyReminderHour,
          minute: _studyReminderMinute,
          cancelOnly: true,
        );
      }
    }
    return status;
  }

  /// Requests Android notification permission ONLY in response to an explicit
  /// user action (Stage 8 "Enable Reminder" or Settings "Allow" / toggle).
  /// Never calls runtime permission request when blocked at app level or
  /// permanently denied.
  Future<NotificationPermissionStatus>
      requestNotificationPermissionExplicitly() async {
    final current = await HomeWidgetBridge.getNotificationPermissionStatus();
    if (current.isGranted ||
        current.requiresSystemSettings ||
        current == NotificationPermissionStatus.unsupported) {
      if (_notificationPermissionStatus != current) {
        _notificationPermissionStatus = current;
        notifyListeners();
      }
      return current;
    }

    await HomeWidgetBridge.requestNotificationPermission();
    final updated = await HomeWidgetBridge.getNotificationPermissionStatus();
    if (_notificationPermissionStatus != updated) {
      _notificationPermissionStatus = updated;
      notifyListeners();
    }
    return updated;
  }

  Future<void> setStudyRemindersEnabled(bool value) async {
    _studyRemindersEnabled = value;
    notifyListeners();
    await _saveToStorage();

    if (value) {
      final status = await HomeWidgetBridge.getNotificationPermissionStatus();
      final changed = _notificationPermissionStatus != status;
      _notificationPermissionStatus = status;
      if (changed) notifyListeners();

      if (status.isGranted) {
        await HomeWidgetBridge.scheduleDailyReminder(
          enabled: true,
          hour: _studyReminderHour,
          minute: _studyReminderMinute,
        );
      } else if (status != NotificationPermissionStatus.unsupported) {
        await HomeWidgetBridge.scheduleDailyReminder(
          enabled: false,
          hour: _studyReminderHour,
          minute: _studyReminderMinute,
          cancelOnly: true,
        );
      }
    } else {
      await HomeWidgetBridge.scheduleDailyReminder(
        enabled: false,
        hour: _studyReminderHour,
        minute: _studyReminderMinute,
      );
    }
  }

  Future<void> setStudyReminderTime(
    int hour,
    int minute, {
    bool enableIfDisabled = false,
  }) async {
    _studyReminderHour = hour.clamp(0, 23);
    _studyReminderMinute = minute.clamp(0, 59);
    if (enableIfDisabled) {
      _studyRemindersEnabled = true;
    }
    notifyListeners();
    await _saveToStorage();

    if (_studyRemindersEnabled) {
      final status = await HomeWidgetBridge.getNotificationPermissionStatus();
      final changed = _notificationPermissionStatus != status;
      _notificationPermissionStatus = status;
      if (changed) notifyListeners();

      if (status.isGranted) {
        await HomeWidgetBridge.scheduleDailyReminder(
          enabled: true,
          hour: _studyReminderHour,
          minute: _studyReminderMinute,
        );
      } else if (status != NotificationPermissionStatus.unsupported) {
        await HomeWidgetBridge.scheduleDailyReminder(
          enabled: false,
          hour: _studyReminderHour,
          minute: _studyReminderMinute,
          cancelOnly: true,
        );
      }
    }
  }

  Future<void> markNotificationPromptShown() async {
    if (_notificationPromptShown) return;
    _notificationPromptShown = true;
    await _saveToStorage();
  }

  // Home Screen Widget Setters & Native Sync
  Future<void> setWidgetSubjectFilter(String filter) async {
    _widgetSubjectFilter = filter;
    _widgetQuestionOffset = 0;
    notifyListeners();
    await _saveToStorage();
    await syncHomeWidget(resetAnswer: true);
  }

  Future<void> setWidgetShowStreak(bool value) async {
    _widgetShowStreak = value;
    notifyListeners();
    await _saveToStorage();
    await syncHomeWidget();
  }

  Future<void> setWidgetDarkTheme(bool value) async {
    _widgetDarkTheme = value;
    notifyListeners();
    await _saveToStorage();
    await syncHomeWidget();
  }

  Future<void> setWidgetRefreshHours(int hours) async {
    _widgetRefreshHours = hours;
    notifyListeners();
    await _saveToStorage();
    await syncHomeWidget();
  }

  Future<void> cycleNextWidgetQuestion() async {
    _widgetQuestionOffset += 1;
    notifyListeners();
    await _saveToStorage();
    await syncHomeWidget(resetAnswer: true);
  }

  Future<void> syncHomeWidget({bool resetAnswer = false}) async {
    final adaptive = buildAdaptiveDrill(subject: _widgetSubject, count: 12);
    final rotationPool = adaptive.isNotEmpty
        ? adaptive
        : LptContentBank.questions.take(12).toList();
    final activeQuestion =
        rotationPool[_widgetQuestionOffset % rotationPool.length];
    await HomeWidgetBridge.updateWidget(
      question: activeQuestion,
      rotationPool: rotationPool,
      refreshHours: _widgetRefreshHours,
      streakDays: _streakDays,
      showStreak: _widgetShowStreak,
      darkMode: _widgetDarkTheme,
      resetAnswer: resetAnswer,
    );
  }

  Future<bool> pinHomeWidget() async {
    await syncHomeWidget(resetAnswer: true);
    return HomeWidgetBridge.requestPinWidget();
  }

  /// Records any answer tapped directly on the phone's Home Screen Widget
  /// into the user's daily streak, SM-2 memory state, and drill count.
  Future<void> syncPendingWidgetAnswer() async {
    final pending = await HomeWidgetBridge.consumePendingAnswer();
    if (pending == null) return;

    final q = allQuestions.firstWhere(
      (item) => item.id == pending.questionId,
      orElse: () => currentWidgetQuestion,
    );
    final now = _now();
    _drillsCompleted += 1;
    _touchDailyStreak();
    _subjectAttempted[q.subject] = (_subjectAttempted[q.subject] ?? 0) + 1;
    if (pending.isCorrect) {
      _subjectCorrect[q.subject] = (_subjectCorrect[q.subject] ?? 0) + 1;
      _incorrectIds.remove(q.id);
    } else {
      _incorrectIds.add(q.id);
    }
    final prevMem = _memoryStates[q.id] ?? QuestionMemoryState(questionId: q.id);
    final updatedMem = prevMem.recordReview(
      isCorrect: pending.isCorrect,
      now: now,
      confidenceLevel: _confidenceLevel,
    );
    _memoryStates[q.id] = updatedMem;
    _dirtyQuestionStateIds.add(q.id);
    _lastSubjectPracticeIso[q.subject] = now.toIso8601String();
    if (updatedMem.nextReviewIso != null) {
      _nextReviewAtIso[q.id] = updatedMem.nextReviewIso!;
    }
    notifyListeners();
    await _saveToStorage();
    _syncProfileInBackground();
    if (_sync.isSignedIn && !_isPreviewMode) {
      unawaited(
        _sync
            .upsertQuestionState(
              questionId: q.id,
              subject: q.subject,
              isBookmarked: _bookmarkedIds.contains(q.id),
              isIncorrect: _incorrectIds.contains(q.id),
              memoryState: updatedMem,
            )
            .then((_) {
          _dirtyQuestionStateIds.remove(q.id);
          _saveToStorage();
        }).catchError((Object e) {
          _markSyncFailed(e);
        }),
      );
    } else {
      _hasPendingSync = true;
      await _saveToStorage();
    }
    await syncHomeWidget();
  }

  // Resumable Quiz Drafts (Offline Convenience)
  void saveQuizDraft(InProgressQuizDraft draft) {
    _inProgressDraft = draft;
    notifyListeners();
    _saveToStorage();
  }

  void clearQuizDraft() {
    if (_inProgressDraft == null) return;
    _inProgressDraft = null;
    notifyListeners();
    _saveToStorage();
  }

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw =
          prefs.getString(_storageKey) ?? prefs.getString('bloom_lpt_user_state_v1');
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _onboardingCompleted = map['onboardingCompleted'] as bool? ?? false;
        final savedStage = (map['onboardingStage'] as num?)?.toInt() ?? 0;
        // If user exited mid-warmup exam (stage 4), re-introduce the warm-up (stage 3)
        _onboardingStage = savedStage == 4 ? 3 : savedStage.clamp(0, 6);
        _warmupScoreCorrect =
            (map['warmupScoreCorrect'] as num?)?.toInt() ?? 0;
        _warmupScoreTotal = (map['warmupScoreTotal'] as num?)?.toInt() ?? 5;
        if (map['initialDiagnosticResult'] is Map) {
          _initialDiagnosticResult = DiagnosticAssessmentRecord.fromJson(
            Map<String, dynamic>.from(map['initialDiagnosticResult'] as Map),
          );
        } else {
          _initialDiagnosticResult = null;
        }
        _accountUserId = map['accountUserId'] as String?;
        final savedVerifyLater = map['isVerifyLaterSession'] as bool? ?? false;
        // Never trap a user in an unfinished unverified onboarding session on restart.
        _isVerifyLaterSession = savedVerifyLater && _onboardingCompleted;
        _pendingVerificationEmail = map['pendingVerificationEmail'] as String?;
        _learnerName = map['learnerName'] as String? ?? '';
        final levelName = map['level'] as String?;
        _level = LptLevel.values.firstWhere(
          (l) => l.name == levelName,
          orElse: () => LptLevel.secondary,
        );
        _major = map['major'] as String? ?? 'English';
        final examIso = map['targetExamDate'] as String?;
        _targetExamDate = examIso != null ? DateTime.tryParse(examIso) : null;
        _educationCourse = map['educationCourse'] as String? ?? 'BSED';
        _curriculumCode = map['curriculumCode'] as String? ?? '';
        _pathwayNeedsClarification =
            map['pathwayNeedsClarification'] as bool? ?? false;
        _contentMajorTag = map['contentMajorTag'] as String?;
        _priorityFocus = map['priorityFocus'] as String? ?? 'balanced';
        _dailyQuestionGoal = (map['dailyQuestionGoal'] as num?)?.toInt() ?? 15;
        _studyStyle = map['studyStyle'] as String? ?? 'mixed';
        _confidenceLevel = map['confidenceLevel'] as String? ?? 'refreshing';

        _streakDays = (map['streakDays'] as num?)?.toInt() ?? 0;
        _bestStreakDays = (map['bestStreakDays'] as num?)?.toInt() ?? _streakDays;
        _lastStudyDateYmd = map['lastStudyDateYmd'] as String?;
        _studyDatesYmd
          ..clear()
          ..addAll(((map['studyDatesYmd'] as List?) ?? []).cast<String>());
        if (_lastStudyDateYmd != null) _studyDatesYmd.add(_lastStudyDateYmd!);
        _drillsCompleted = (map['drillsCompleted'] as num?)?.toInt() ?? 0;
        _hasPendingSync = map['hasPendingSync'] as bool? ?? false;
        _pendingCloudReset = map['pendingCloudReset'] as bool? ?? false;

        _isDarkMode = map['isDarkMode'] as bool? ?? false;
        _textScale = (map['textScale'] as num?)?.toDouble() ?? 1.0;
        _reducedMotion = map['reducedMotion'] as bool? ?? false;
        _languageCode = map['languageCode'] as String? ?? 'en';
        _studyRemindersEnabled = map['studyRemindersEnabled'] as bool? ?? false;
        _studyReminderHour = (map['studyReminderHour'] as num?)?.toInt() ?? 19;
        _studyReminderMinute = (map['studyReminderMinute'] as num?)?.toInt() ?? 0;
        _defaultInstantFeedback =
            map['defaultInstantFeedback'] as bool? ?? true;
        _profilePhotoPath = map['profilePhotoPath'] as String?;
        _coverPhotoPath = map['coverPhotoPath'] as String?;
        _profileBio = map['profileBio'] as String? ?? '';
        _featuredMilestoneIds
          ..clear()
          ..addAll(
            ((map['featuredMilestoneIds'] as List?) ?? [])
                .cast<String>()
                .take(3),
          );
        _profilePosts
          ..clear()
          ..addAll(
            ((map['profilePosts'] as List?) ?? [])
                .whereType<Map>()
                .map(
                  (m) => ProfileActivityPost.fromJson(
                    Map<String, dynamic>.from(m),
                  ),
                ),
          );
        _moduleNotes.clear();
        final rawNotes = map['moduleNotes'];
        if (rawNotes is Map) {
          for (final entry in rawNotes.entries) {
            final k = entry.key.toString();
            final v = entry.value?.toString().trim() ?? '';
            if (v.isNotEmpty) _moduleNotes[k] = v;
          }
        }
        _notificationPromptShown =
            map['notificationPromptShown'] as bool? ?? false;
        _starterChecklistSkipped =
            map['starterChecklistSkipped'] as bool? ?? false;
        _localDeviceSessionId = map['localDeviceSessionId'] as String?;
        _widgetSubjectFilter =
            map['widgetSubjectFilter'] as String? ?? 'adaptive';
        _widgetShowStreak = map['widgetShowStreak'] as bool? ?? true;
        _widgetDarkTheme = map['widgetDarkTheme'] as bool? ?? false;
        _widgetRefreshHours =
            (map['widgetRefreshHours'] as num?)?.toInt() ?? 24;
        _widgetQuestionOffset =
            (map['widgetQuestionOffset'] as num?)?.toInt() ?? 0;

        _lastOpenedModuleId = map['lastOpenedModuleId'] as String?;
        final modProg = map['moduleProgress'] as Map<String, dynamic>?;
        if (modProg != null) {
          _moduleProgress
            ..clear()
            ..addEntries(
              modProg.entries.map(
                (e) => MapEntry(e.key, (e.value as num).toDouble()),
              ),
            );
        }

        _savedModuleIds
          ..clear()
          ..addAll(((map['savedModuleIds'] as List?) ?? []).cast<String>());
        _bookmarkedIds
          ..clear()
          ..addAll(((map['bookmarkedIds'] as List?) ?? []).cast<String>());
        _incorrectIds
          ..clear()
          ..addAll(((map['incorrectIds'] as List?) ?? []).cast<String>());

        final rawReviews = map['nextReviewAtIso'] as Map<String, dynamic>?;
        if (rawReviews != null) {
          _nextReviewAtIso
            ..clear()
            ..addEntries(
              rawReviews.entries.map((e) => MapEntry(e.key, e.value.toString())),
            );
        }

        final rawMem = map['memoryStates'] as Map<String, dynamic>?;
        if (rawMem != null) {
          _memoryStates
            ..clear()
            ..addEntries(
              rawMem.entries.map(
                (e) => MapEntry(
                  e.key,
                  QuestionMemoryState.fromJson(
                    Map<String, dynamic>.from(e.value as Map),
                  ),
                ),
              ),
            );
        }

        _dirtyQuestionStateIds
          ..clear()
          ..addAll(
            ((map['dirtyQuestionStateIds'] as List?) ?? []).cast<String>(),
          );
        _sm2CloudMigrated = map['sm2CloudMigrated'] as bool? ?? false;

        final rawLastSubj =
            map['lastSubjectPracticeIso'] as Map<String, dynamic>?;
        if (rawLastSubj != null) {
          _lastSubjectPracticeIso.clear();
          for (final s in LptSubject.values) {
            final iso = rawLastSubj[s.name] as String?;
            if (iso != null) _lastSubjectPracticeIso[s] = iso;
          }
        }

        final rawSessions = (map['sessions'] as List?) ?? [];
        _sessions
          ..clear()
          ..addAll(
            rawSessions.map(
              (item) => QuizSessionRecord.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            ),
          );

        final rawAttempts = map['attemptStats'] as Map<String, dynamic>?;
        if (rawAttempts != null) {
          _attemptStats
            ..clear()
            ..addEntries(
              rawAttempts.entries.map(
                (e) => MapEntry(
                  e.key,
                  QuizAttemptStats.fromJson(
                    Map<String, dynamic>.from(e.value as Map),
                  ),
                ),
              ),
            );
        }

        if (map['inProgressDraft'] is Map) {
          _inProgressDraft = InProgressQuizDraft.fromJson(
            Map<String, dynamic>.from(map['inProgressDraft'] as Map),
          );
        }

        final corr = map['subjectCorrect'] as Map<String, dynamic>?;
        final att = map['subjectAttempted'] as Map<String, dynamic>?;
        _subjectCorrect.clear();
        _subjectAttempted.clear();
        for (final s in LptSubject.values) {
          if (corr != null && corr[s.name] != null) {
            _subjectCorrect[s] = (corr[s.name] as num).toInt();
          }
          if (att != null && att[s.name] != null) {
            _subjectAttempted[s] = (att[s.name] as num).toInt();
          }
        }
      }
      // Hydrate offline cache of any newly published remote CMS questions
      final rawCms = prefs.getString(_cmsCacheKey);
      if (rawCms != null && rawCms.isNotEmpty) {
        try {
          final list = jsonDecode(rawCms) as List<dynamic>;
          final parsed = list
              .whereType<Map>()
              .map((m) => LptQuestion.fromCmsJson(Map<String, dynamic>.from(m)))
              .toList();
          if (parsed.isNotEmpty) {
            _remoteCmsQuestions
              ..clear()
              ..addAll(parsed);
            _remoteCmsVersion++;
          }
        } catch (_) {
          // Ignore malformed CMS cache
        }
      }
    } catch (_) {
      // Fallback safely to zero-state
    } finally {
      _isLoaded = true;
      _ensureAuthListener();
      reconcileStreakForToday();
      notifyListeners();
    }

    if (_sync.isSignedIn) {
      _ensureActiveSessionListener();
      unawaited(syncWithCloud());
    }
  }

  void _clearAccountLocalState() {
    _onboardingCompleted = false;
    _onboardingStage = 0;
    _warmupScoreCorrect = 0;
    _warmupScoreTotal = 5;
    _initialDiagnosticResult = null;
    _showHomeFeatureTour = false;
    _learnerName = '';
    _level = LptLevel.secondary;
    _major = 'English';
    _targetExamDate = null;
    _educationCourse = 'BSED';
    _curriculumCode = '';
    _pathwayNeedsClarification = false;
    _contentMajorTag = null;
    _priorityFocus = 'balanced';
    _dailyQuestionGoal = 15;
    _studyStyle = 'mixed';
    _confidenceLevel = 'refreshing';
    _streakDays = 0;
    _bestStreakDays = 0;
    _lastStudyDateYmd = null;
    _studyDatesYmd.clear();
    _drillsCompleted = 0;
    _hasPendingSync = false;
    _pendingCloudReset = false;
    _moduleProgress.clear();
    _moduleScrollOffsets.clear();
    _lastOpenedModuleId = null;
    _savedModuleIds.clear();
    _bookmarkedIds.clear();
    _incorrectIds.clear();
    _nextReviewAtIso.clear();
    _memoryStates.clear();
    _dirtyQuestionStateIds.clear();
    _sm2CloudMigrated = false;
    _lastSubjectPracticeIso.clear();
    _sessions.clear();
    _attemptStats.clear();
    _subjectCorrect.clear();
    _subjectAttempted.clear();
    _inProgressDraft = null;
    _profilePhotoPath = null;
    _coverPhotoPath = null;
    _profileBio = '';
    _featuredMilestoneIds.clear();
    _profilePosts.clear();
    _moduleNotes.clear();
    _starterChecklistSkipped = false;
  }

  Future<bool> _hasCompletedSurveyLocally({String? uid, String? email}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_completedSurveysKey) ?? const [];
      if (uid != null && uid.isNotEmpty && list.contains('uid:$uid')) {
        return true;
      }
      final normEmail = email?.trim().toLowerCase();
      if (normEmail != null &&
          normEmail.isNotEmpty &&
          list.contains('email:$normEmail')) {
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> _markSurveyCompletedLocally({String? uid, String? email}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final set = (prefs.getStringList(_completedSurveysKey) ?? const []).toSet();
      if (uid != null && uid.isNotEmpty) set.add('uid:$uid');
      final normEmail = email?.trim().toLowerCase();
      if (normEmail != null && normEmail.isNotEmpty) {
        set.add('email:$normEmail');
      }
      await prefs.setStringList(_completedSurveysKey, set.toList());
    } catch (_) {}
  }

  Future<bool> _hasSkippedChecklistLocally({String? uid, String? email}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_skippedChecklistsKey) ?? const [];
      if (uid != null && uid.isNotEmpty && list.contains('uid:$uid')) {
        return true;
      }
      final normEmail = email?.trim().toLowerCase();
      if (normEmail != null &&
          normEmail.isNotEmpty &&
          list.contains('email:$normEmail')) {
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> _markChecklistSkippedLocally({String? uid, String? email}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final set =
          (prefs.getStringList(_skippedChecklistsKey) ?? const []).toSet();
      if (uid != null && uid.isNotEmpty) set.add('uid:$uid');
      final normEmail = email?.trim().toLowerCase();
      if (normEmail != null && normEmail.isNotEmpty) {
        set.add('email:$normEmail');
      }
      await prefs.setStringList(_skippedChecklistsKey, set.toList());
    } catch (_) {}
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final trimmedName = fullName?.trim();
    final res = await _sync.signUp(
      email: email,
      password: password,
      fullName: trimmedName,
    );
    if (res.session != null) {
      _isPreviewMode = false;
      _isVerifyLaterSession = false;
      _pendingVerificationEmail = null;
      _clearAccountLocalState();
      _accountUserId = _sync.userId;
      _onboardingCompleted = await _hasCompletedSurveyLocally(
        uid: _accountUserId,
        email: email,
      );
      if (trimmedName != null && trimmedName.isNotEmpty) {
        _learnerName = trimmedName;
      } else if (_sync.userFullName != null) {
        _learnerName = _sync.userFullName!;
      }
      await _saveToStorage();
      await syncWithCloud();
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<void> verifySignupCode({
    required String email,
    required String code,
  }) async {
    _manualAuthInFlight = true;
    try {
      await _sync.verifySignupOtp(email: email, token: code);
      _isPreviewMode = false;
      _isVerifyLaterSession = false;
      _pendingVerificationEmail = null;
      _clearAccountLocalState();
      _accountUserId = _sync.userId;
      _onboardingCompleted = await _hasCompletedSurveyLocally(
        uid: _accountUserId,
        email: email,
      );
      if (_sync.userFullName != null) {
        _learnerName = _sync.userFullName!;
      }
      await _saveToStorage();
      await _claimLocalDeviceSession();
      await syncWithCloud();
      notifyListeners();
    } finally {
      _manualAuthInFlight = false;
    }
  }

  Future<void> resendSignupCode({required String email}) async {
    await _sync.resendSignupOtp(email: email);
  }

  Future<void> sendPasswordReset({required String email}) async {
    await _sync.resetPasswordForEmail(email: email);
  }

  Future<bool> signInWithGoogle() async {
    return _sync.signInWithGoogle();
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _manualAuthInFlight = true;
    try {
      await _sync.signIn(email: email, password: password);
      _isPreviewMode = false;
      _isVerifyLaterSession = false;
      _pendingVerificationEmail = null;
      final uid = _sync.userId;
      if (uid != null && uid != _accountUserId) {
        _clearAccountLocalState();
        _accountUserId = uid;
      }
      // Respect cloud `survey_completed` (e.g. false for newly admin-created
      // learners) instead of blindly skipping onboarding before syncWithCloud.
      _onboardingCompleted = await _hasCompletedSurveyLocally(
        uid: uid,
        email: email,
      );
      _starterChecklistSkipped = await _hasSkippedChecklistLocally(
        uid: uid,
        email: email,
      );
      if (_learnerName.trim().isEmpty && _sync.userFullName != null) {
        _learnerName = _sync.userFullName!;
      }
      await _saveToStorage();
      await _claimLocalDeviceSession();
      await syncWithCloud();
      if (_onboardingCompleted) {
        await _markSurveyCompletedLocally(uid: uid, email: email);
      }
      if (_starterChecklistSkipped) {
        await _markChecklistSkippedLocally(uid: uid, email: email);
      }
      notifyListeners();
    } finally {
      _manualAuthInFlight = false;
    }
  }

  Future<void> continueWithoutEmailVerification({
    required String email,
    String? fullName,
  }) async {
    _isPreviewMode = false;
    _isVerifyLaterSession = true;
    _pendingVerificationEmail = email.trim();
    _clearAccountLocalState();
    _onboardingCompleted = await _hasCompletedSurveyLocally(email: email);
    _starterChecklistSkipped = await _hasSkippedChecklistLocally(email: email);
    final trimmedName = fullName?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      _learnerName = trimmedName;
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> signOut({bool displaced = false}) async {
    _teardownActiveSessionListener();
    // Best-effort flush of pending profile changes (e.g. skipped checklist, bio,
    // notes) before revoking the auth token so quick logouts never drop writes.
    if (!displaced && _sync.isSignedIn && !_isPreviewMode && _hasPendingSync) {
      try {
        await _upsertCurrentProfile().timeout(const Duration(seconds: 2));
      } catch (_) {
        // Proceed with clean logout even when offline
      }
    }
    try {
      await _sync.signOut(localOnly: true);
    } catch (_) {
      // Allow clean local logout even when offline
    } finally {
      _isPreviewMode = false;
      _isVerifyLaterSession = false;
      _pendingVerificationEmail = null;
      _accountUserId = null;
      _localDeviceSessionId = null;
      _syncQueuedAfterCurrent = false;
      _sessionDisplacedNotice = displaced
          ? 'You were signed out because this account was logged in on another device.'
          : null;
      _clearAccountLocalState();
      _remoteCmsQuestions.clear();
      // Cancel any scheduled native Android reminder so a logged-out device
      // never receives study alerts.
      unawaited(
        HomeWidgetBridge.scheduleDailyReminder(
          enabled: false,
          hour: _studyReminderHour,
          minute: _studyReminderMinute,
        ),
      );
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_storageKey);
        await prefs.remove('bloom_lpt_user_state_v1');
        await prefs.remove(_cmsCacheKey);
      } catch (_) {}
      await _saveToStorage();
      notifyListeners();
    }
  }

  List<QuestionStateSyncPayload> _buildQuestionStatePayloads(
    Iterable<String> questionIds,
  ) {
    final questionById = <String, LptQuestion>{
      for (final q in LptContentBank.questions) q.id: q,
      for (final q in _remoteCmsQuestions) q.id: q,
    };
    final payloads = <QuestionStateSyncPayload>[];
    for (final qId in questionIds) {
      final q = questionById[qId];
      if (q == null) continue;
      final mem = _memoryStates[qId];
      payloads.add(
        QuestionStateSyncPayload(
          questionId: qId,
          subject: q.subject,
          isBookmarked: _bookmarkedIds.contains(qId),
          isIncorrect: _incorrectIds.contains(qId),
          memoryState: mem,
          nextReviewAt: DateTime.tryParse(_nextReviewAtIso[qId] ?? ''),
        ),
      );
    }
    return payloads;
  }

  /// Deduplicated two-way cloud sync with pull-first SM-2 conflict resolution,
  /// batched upserts, and safe local-to-cloud migration.
  Future<void> syncWithCloud() async {
    if (!_sync.isSignedIn || _isPreviewMode) return;
    if (_isSyncing) {
      _syncQueuedAfterCurrent = true;
      await _activeSyncFuture;
      return;
    }
    _activeSyncFuture = _runSyncWithCloud();
    await _activeSyncFuture;
  }

  Future<void> _runSyncWithCloud() async {
    _isSyncing = true;
    _lastSyncError = null;
    notifyListeners();

    try {
      final uid = _sync.userId;
      if (uid != null && _accountUserId != null && uid != _accountUserId) {
        _clearAccountLocalState();
      }
      if (uid != null) _accountUserId = uid;

      // If the user ran "Reset All Progress" while offline, clear cloud
      // progress BEFORE pulling so wiped sessions/SM-2 rows never resurrect!
      if (_pendingCloudReset) {
        await _sync.clearCloudProgress();
        await _upsertCurrentProfile();
        _pendingCloudReset = false;
        _hasPendingSync = false;
        _isOffline = false;
        await _saveToStorage();
        return;
      }

      // Pull cloud state first so we never blindly overwrite newer cloud SM-2 data
      final snapshot = await _sync.pullCloudState();
      // Abort if user signed out or switched accounts while pull was in flight
      if (_isDisposed || !_sync.isSignedIn || _sync.userId != uid) {
        return;
      }
      final idsToUpload = <String>{..._dirtyQuestionStateIds};

      if (snapshot != null) {
        if (snapshot.cmsQuestionsLoaded) {
          _remoteCmsQuestions
            ..clear()
            ..addAll(snapshot.cmsQuestions);
          _remoteCmsVersion++;
          if (snapshot.cmsQuestions.isEmpty) {
            unawaited(
              SharedPreferences.getInstance()
                  .then((p) => p.remove(_cmsCacheKey))
                  .catchError((_) => false),
            );
          } else {
            unawaited(_saveCmsCacheToStorage(snapshot.cmsQuestions));
          }
        } else if (snapshot.cmsQuestions.isNotEmpty) {
          _remoteCmsQuestions
            ..clear()
            ..addAll(snapshot.cmsQuestions);
          _remoteCmsVersion++;
          unawaited(_saveCmsCacheToStorage(snapshot.cmsQuestions));
        }

        if (snapshot.hasAnyData) {
          final profile = snapshot.profile;
          if (profile != null) {
            final remoteSessionId =
                (profile['active_session_id'] as String?)?.trim();
            if (remoteSessionId != null &&
                remoteSessionId.isNotEmpty &&
                !_claimingDeviceSession) {
              if (_localDeviceSessionId == null ||
                  remoteSessionId != _localDeviceSessionId) {
                await signOut(displaced: true);
                return;
              }
            }
            final cloudName = (profile['learner_name'] as String?)?.trim();
            if (cloudName != null && cloudName.isNotEmpty) {
              _learnerName = cloudName;
            } else if (_learnerName.trim().isEmpty &&
                _sync.userFullName != null) {
              _learnerName = _sync.userFullName!;
            }
            final levelStr = profile['lpt_level'] as String?;
            _level = LptLevel.values.firstWhere(
              (l) => l.name == levelStr,
              orElse: () => _level,
            );
            _major = profile['major'] as String? ?? _major;
            final examStr = profile['target_exam_date'] as String?;
            if (examStr != null) {
              _targetExamDate = DateTime.tryParse(examStr) ?? _targetExamDate;
            }
            final cloudStreak = (profile['streak_days'] as num?)?.toInt() ?? 0;
            final cloudBest =
                (profile['best_streak_days'] as num?)?.toInt() ?? 0;
            if (cloudStreak > _streakDays) _streakDays = cloudStreak;
            if (cloudBest > _bestStreakDays) _bestStreakDays = cloudBest;
            _lastStudyDateYmd =
                profile['last_study_date'] as String? ?? _lastStudyDateYmd;
            final cloudDates =
                (profile['study_dates'] as List?)?.cast<String>() ?? const [];
            _studyDatesYmd.addAll(cloudDates);
            final cloudDrills =
                (profile['drills_completed'] as num?)?.toInt() ?? 0;
            if (cloudDrills > _drillsCompleted) _drillsCompleted = cloudDrills;
            _educationCourse =
                profile['education_course'] as String? ?? _educationCourse;
            _priorityFocus =
                profile['priority_focus'] as String? ?? _priorityFocus;
            _dailyQuestionGoal =
                (profile['daily_question_goal'] as num?)?.toInt() ??
                    _dailyQuestionGoal;
            _studyStyle = profile['study_style'] as String? ?? _studyStyle;
            _confidenceLevel =
                profile['confidence_level'] as String? ?? _confidenceLevel;
            final cloudSurveyDone = profile['survey_completed'] as bool?;
            final hasExistingCloudActivity =
                cloudDrills > 0 ||
                profile['starter_checklist_skipped'] == true ||
                snapshot.sessions.isNotEmpty ||
                snapshot.moduleProgress.isNotEmpty ||
                snapshot.questionStates.isNotEmpty;
            if (cloudSurveyDone == true) {
              _onboardingCompleted = true;
              unawaited(
                _markSurveyCompletedLocally(
                  uid: uid,
                  email: _sync.userEmail,
                ),
              );
            } else if (hasExistingCloudActivity || _onboardingCompleted) {
              // Existing account with cloud activity or local completion —
              // never re-trigger new-account onboarding, and repair cloud flag!
              _onboardingCompleted = true;
              _hasPendingSync = true;
              unawaited(
                _markSurveyCompletedLocally(
                  uid: uid,
                  email: _sync.userEmail,
                ),
              );
            } else if (cloudSurveyDone == null) {
              _onboardingCompleted = true;
            }
            final cloudBio = (profile['profile_bio'] as String?)?.trim();
            if (cloudBio != null &&
                (cloudBio.isNotEmpty || _profileBio.isEmpty)) {
              _profileBio = cloudBio;
            }
            final cloudFeatured =
                (profile['featured_milestones'] as List?)?.cast<String>() ??
                    const [];
            if (cloudFeatured.isNotEmpty) {
              _featuredMilestoneIds
                ..clear()
                ..addAll(cloudFeatured.toSet().take(3));
            }
            final cloudNotes = profile['module_notes'];
            if (cloudNotes is Map) {
              for (final entry in cloudNotes.entries) {
                final key = entry.key.toString();
                final val = entry.value?.toString().trim() ?? '';
                if (val.isNotEmpty && !_moduleNotes.containsKey(key)) {
                  _moduleNotes[key] = val;
                }
              }
            }
            if (profile['starter_checklist_skipped'] == true) {
              _starterChecklistSkipped = true;
              unawaited(
                _markChecklistSkippedLocally(
                  uid: uid,
                  email: _sync.userEmail,
                ),
              );
            } else if (_starterChecklistSkipped) {
              // Local device knows this user skipped the checklist; repair cloud
              _hasPendingSync = true;
            }
            final cloudPhoto =
                (profile['profile_photo_url'] as String?)?.trim();
            if (cloudPhoto != null &&
                cloudPhoto.isNotEmpty &&
                (_profilePhotoPath == null || _profilePhotoPath!.isEmpty)) {
              _profilePhotoPath = cloudPhoto;
            }
            final cloudCover = (profile['cover_photo_url'] as String?)?.trim();
            if (cloudCover != null &&
                cloudCover.isNotEmpty &&
                (_coverPhotoPath == null || _coverPhotoPath!.isEmpty)) {
              _coverPhotoPath = cloudCover;
            }
            reconcileStreakForToday();
          } else {
            _onboardingCompleted = true;
          }

          // Deduplicate sessions by client_session_id
          final byId = <String, QuizSessionRecord>{
            for (final s in _sessions) s.id: s,
          };
          for (final row in snapshot.sessions) {
            final id = row['client_session_id'] as String? ??
                (row['id'] as String? ?? '');
            if (id.isEmpty) continue;
            byId[id] = QuizSessionRecord(
              id: id,
              quizKey: row['title'] as String? ?? 'drill',
              title: row['title'] as String? ?? 'Drill Session',
              timestampIso: row['completed_at'] as String? ??
                  DateTime.now().toIso8601String(),
              totalItems: (row['total_items'] as num?)?.toInt() ?? 0,
              correctCount: (row['correct_count'] as num?)?.toInt() ?? 0,
              scorePercent: (row['score_percent'] as num?)?.toInt() ?? 0,
              mode: (row['is_timed_exam'] as bool? ?? false)
                  ? QuizMode.mockExam
                  : QuizMode.practice,
              subjectName: row['subject_name'] as String?,
            );
          }
          final mergedSessions = byId.values.toList()
            ..sort((a, b) => b.timestampIso.compareTo(a.timestampIso));
          _sessions
            ..clear()
            ..addAll(mergedSessions.take(40));

          for (final row in snapshot.attemptStats) {
            final key = row['quiz_key'] as String?;
            if (key == null) continue;
            final cloudStat = QuizAttemptStats(
              quizKey: key,
              firstScore: (row['first_score'] as num?)?.toInt() ?? 0,
              latestScore: (row['latest_score'] as num?)?.toInt() ?? 0,
              bestScore: (row['best_score'] as num?)?.toInt() ?? 0,
              attemptCount: (row['attempt_count'] as num?)?.toInt() ?? 1,
            );
            final existing = _attemptStats[key];
            if (existing == null ||
                cloudStat.attemptCount >= existing.attemptCount) {
              _attemptStats[key] = cloudStat;
            }
          }

          // Merge full SM-2 question states with deterministic conflict resolution
          final cloudSeenIds = <String>{};
          for (final row in snapshot.questionStates) {
            final qId = row['question_id'] as String?;
            if (qId == null || qId.isEmpty) continue;
            cloudSeenIds.add(qId);

            final cloudMem = QuestionMemoryState.fromCloudRow(row);
            final localMem = _memoryStates[qId];
            final hasLocalDirty = _dirtyQuestionStateIds.contains(qId);

            if (localMem == null) {
              // Fresh device or unseen locally -> restore exact cloud SM-2 state
              if (row['is_bookmarked'] == true) _bookmarkedIds.add(qId);
              if (row['is_incorrect'] == true) _incorrectIds.add(qId);
              if (cloudMem.hasSm2History || cloudMem.nextReviewIso != null) {
                _memoryStates[qId] = cloudMem;
                if (cloudMem.nextReviewIso != null) {
                  _nextReviewAtIso[qId] = cloudMem.nextReviewIso!;
                }
              }
            } else {
              // Both local and cloud exist -> resolve conflict safely
              final resolved = QuestionMemoryState.resolveConflict(
                local: localMem,
                cloud: cloudMem,
                hasLocalPendingSync: hasLocalDirty,
              );
              _memoryStates[qId] = resolved.merged;
              if (resolved.merged.nextReviewIso != null) {
                _nextReviewAtIso[qId] = resolved.merged.nextReviewIso!;
              }
              if (resolved.shouldUploadMerged) {
                idsToUpload.add(qId);
                if (!hasLocalDirty && row['is_bookmarked'] == true) {
                  _bookmarkedIds.add(qId);
                }
              } else {
                // Cloud won -> align bookmark/incorrect flags unless locally dirty
                if (!hasLocalDirty) {
                  if (row['is_bookmarked'] == true) {
                    _bookmarkedIds.add(qId);
                  } else {
                    _bookmarkedIds.remove(qId);
                  }
                  if (row['is_incorrect'] == true) {
                    _incorrectIds.add(qId);
                  } else {
                    _incorrectIds.remove(qId);
                  }
                }
              }
            }
          }

          // Safe migration: any local SM-2 records not yet in cloud get queued for upload
          if (!_sm2CloudMigrated) {
            for (final qId in _memoryStates.keys) {
              if (!cloudSeenIds.contains(qId) &&
                  (_memoryStates[qId]?.hasSm2History ?? false)) {
                idsToUpload.add(qId);
              }
            }
          }

          // Reconstruct per-subject accuracy counters on fresh devices / re-login
          if (_subjectAttempted.isEmpty && _sessions.isNotEmpty) {
            for (final s in _sessions) {
              final subj = s.subject;
              if (subj != null) {
                _subjectAttempted[subj] =
                    (_subjectAttempted[subj] ?? 0) + s.totalItems;
                _subjectCorrect[subj] =
                    (_subjectCorrect[subj] ?? 0) + s.correctCount;
                _lastSubjectPracticeIso.putIfAbsent(subj, () => s.timestampIso);
              }
            }
          }

          for (final row in snapshot.moduleProgress) {
            final mId = row['module_id'] as String?;
            if (mId == null) continue;
            final cloudProg = (row['progress'] as num?)?.toDouble() ?? 0.0;
            final localProg = _moduleProgress[mId] ?? 0.0;
            _moduleProgress[mId] =
                cloudProg > localProg ? cloudProg : localProg;
            if (row['is_saved'] == true) _savedModuleIds.add(mId);
          }

          // Push any pending offline/migrated/merged changes after pulling & resolving
          if (_hasPendingSync && _onboardingCompleted) {
            await _pushFullStateToCloud(questionStateIdsOverride: idsToUpload);
          } else if (_hasPendingSync) {
            await _migrateOfflinePhotosToStorage();
            await _upsertCurrentProfile();
            await _uploadQuestionStates(idsToUpload);
          } else {
            await _uploadQuestionStates(idsToUpload);
          }
        } else if (_onboardingCompleted) {
          await _pushFullStateToCloud();
        } else {
          await _uploadQuestionStates(idsToUpload);
        }
      }

      // Abort commit if user signed out while upload was in flight
      if (_isDisposed || !_sync.isSignedIn || _sync.userId != uid) {
        return;
      }
      _dirtyQuestionStateIds.removeAll(idsToUpload);
      _sm2CloudMigrated = true;
      _hasPendingSync = _dirtyQuestionStateIds.isNotEmpty;
      _isOffline = false;
      await _saveToStorage();
    } catch (e) {
      _hasPendingSync = true;
      _lastSyncError = e.toString();
      final lower = _lastSyncError!.toLowerCase();
      if (lower.contains('socket') ||
          lower.contains('host lookup') ||
          lower.contains('network') ||
          lower.contains('timed out') ||
          lower.contains('timeout') ||
          lower.contains('clientexception')) {
        _isOffline = true;
      }
      await _saveToStorage();
    } finally {
      _isSyncing = false;
      notifyListeners();
      if (_syncQueuedAfterCurrent && _sync.isSignedIn && !_isDisposed) {
        _syncQueuedAfterCurrent = false;
        await _runSyncWithCloud();
      } else {
        _syncQueuedAfterCurrent = false;
        _activeSyncFuture = null;
      }
    }
  }

  Future<void> _uploadQuestionStates(Set<String> questionIds) async {
    if (questionIds.isEmpty) return;
    final payloads = _buildQuestionStatePayloads(questionIds);
    if (payloads.isNotEmpty) {
      await _sync.upsertQuestionStatesBatch(payloads);
    }
  }

  Future<void> _upsertCurrentProfile() => _sync.upsertProfile(
        learnerName: _learnerName,
        level: _level,
        major: _major,
        targetExamDate: _targetExamDate,
        streakDays: _streakDays,
        bestStreakDays: _bestStreakDays,
        lastStudyDateYmd: _lastStudyDateYmd,
        studyDates: _studyDatesYmd.toList()..sort(),
        drillsCompleted: _drillsCompleted,
        surveyCompleted: _onboardingCompleted,
        educationCourse: _educationCourse,
        priorityFocus: _priorityFocus,
        dailyQuestionGoal: _dailyQuestionGoal,
        studyStyle: _studyStyle,
        confidenceLevel: _confidenceLevel,
        profileBio: _profileBio,
        featuredMilestones: _featuredMilestoneIds,
        moduleNotes: _moduleNotes,
        starterChecklistSkipped: _starterChecklistSkipped,
        profilePhotoUrl: _profilePhotoPath,
        coverPhotoUrl: _coverPhotoPath,
      );

  Future<void> _migrateOfflinePhotosToStorage() async {
    Future<String?> tryUpload(String? current, {required bool isCover}) async {
      if (current == null || !current.startsWith('data:image/')) return current;
      final commaIdx = current.indexOf(',');
      if (commaIdx == -1) return current;
      try {
        final bytes = base64Decode(current.substring(commaIdx + 1));
        if (bytes.isEmpty) return current;
        final uploadedUrl = await _sync.uploadProfileMedia(
          bytes: bytes,
          isCover: isCover,
        );
        return (uploadedUrl != null && uploadedUrl.isNotEmpty)
            ? uploadedUrl
            : current;
      } catch (_) {
        return current;
      }
    }

    final nextAvatar = await tryUpload(_profilePhotoPath, isCover: false);
    final nextCover = await tryUpload(_coverPhotoPath, isCover: true);
    var changed = false;
    if (nextAvatar != _profilePhotoPath) {
      _profilePhotoPath = nextAvatar;
      changed = true;
    }
    if (nextCover != _coverPhotoPath) {
      _coverPhotoPath = nextCover;
      changed = true;
    }
    if (changed) {
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> _pushFullStateToCloud({
    Set<String>? questionStateIdsOverride,
  }) async {
    if (!_sync.isSignedIn || _isPreviewMode) return;
    await _migrateOfflinePhotosToStorage();
    await _upsertCurrentProfile();
    for (final s in _sessions.take(25)) {
      await _sync.upsertSession(s);
    }
    for (final stat in _attemptStats.values) {
      await _sync.upsertAttemptStats(stat);
    }
    final allModuleIds = <String>{
      ..._moduleProgress.keys,
      ..._savedModuleIds,
    };
    for (final mId in allModuleIds) {
      await _sync.upsertModuleProgress(
        moduleId: mId,
        progress: _moduleProgress[mId] ?? 0.0,
        isSaved: _savedModuleIds.contains(mId),
      );
    }
    final allQuestionStateIds = questionStateIdsOverride ??
        <String>{
          ..._bookmarkedIds,
          ..._incorrectIds,
          ..._nextReviewAtIso.keys,
          ..._memoryStates.keys,
        };
    final payloads = _buildQuestionStatePayloads(allQuestionStateIds);
    if (payloads.isNotEmpty) {
      await _sync.upsertQuestionStatesBatch(payloads);
    }
  }

  Future<void> _saveCmsCacheToStorage(List<LptQuestion> questions) async {
    try {
      // Only persist remote questions not already identical to bundled IDs
      // (or newly added/updated CMS questions) to keep disk usage minimal.
      final bundledIds = {for (final q in LptContentBank.questions) q.id};
      final extraOrUpdated = questions
          .where(
            (q) =>
                q.reviewStatus == QuestionReviewStatus.published &&
                !bundledIds.contains(q.id),
          )
          .toList();
      final prefs = await SharedPreferences.getInstance();
      if (extraOrUpdated.isEmpty) {
        await prefs.remove(_cmsCacheKey);
      } else {
        await prefs.setString(
          _cmsCacheKey,
          jsonEncode(extraOrUpdated.map((q) => q.toCmsJson()).toList()),
        );
      }
    } catch (_) {
      // Ignore cache write errors in non-persistent environments
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'onboardingCompleted': _onboardingCompleted,
        'onboardingStage': _onboardingStage,
        'warmupScoreCorrect': _warmupScoreCorrect,
        'warmupScoreTotal': _warmupScoreTotal,
        'initialDiagnosticResult': _initialDiagnosticResult?.toJson(),
        'accountUserId': _accountUserId,
        'isVerifyLaterSession': _isVerifyLaterSession,
        'pendingVerificationEmail': _pendingVerificationEmail,
        'learnerName': _learnerName,
        'level': _level.name,
        'major': _major,
        'targetExamDate': _targetExamDate?.toIso8601String(),
        'educationCourse': _educationCourse,
        'curriculumCode': _curriculumCode,
        'pathwayNeedsClarification': _pathwayNeedsClarification,
        'contentMajorTag': _contentMajorTag,
        'priorityFocus': _priorityFocus,
        'dailyQuestionGoal': _dailyQuestionGoal,
        'studyStyle': _studyStyle,
        'confidenceLevel': _confidenceLevel,
        'streakDays': _streakDays,
        'bestStreakDays': _bestStreakDays,
        'lastStudyDateYmd': _lastStudyDateYmd,
        'studyDatesYmd': _studyDatesYmd.toList()..sort(),
        'drillsCompleted': _drillsCompleted,
        'hasPendingSync': _hasPendingSync,
        'pendingCloudReset': _pendingCloudReset,
        'isDarkMode': _isDarkMode,
        'textScale': _textScale,
        'reducedMotion': _reducedMotion,
        'languageCode': _languageCode,
        'studyRemindersEnabled': _studyRemindersEnabled,
        'studyReminderHour': _studyReminderHour,
        'studyReminderMinute': _studyReminderMinute,
        'defaultInstantFeedback': _defaultInstantFeedback,
        'profilePhotoPath': _profilePhotoPath,
        'coverPhotoPath': _coverPhotoPath,
        'profileBio': _profileBio,
        'featuredMilestoneIds': _featuredMilestoneIds,
        'profilePosts': _profilePosts.map((p) => p.toJson()).toList(),
        'moduleNotes': _moduleNotes,
        'notificationPromptShown': _notificationPromptShown,
        'starterChecklistSkipped': _starterChecklistSkipped,
        'localDeviceSessionId': _localDeviceSessionId,
        'widgetSubjectFilter': _widgetSubjectFilter,
        'widgetShowStreak': _widgetShowStreak,
        'widgetDarkTheme': _widgetDarkTheme,
        'widgetRefreshHours': _widgetRefreshHours,
        'widgetQuestionOffset': _widgetQuestionOffset,
        'lastOpenedModuleId': _lastOpenedModuleId,
        'moduleProgress': _moduleProgress,
        'savedModuleIds': _savedModuleIds.toList(),
        'bookmarkedIds': _bookmarkedIds.toList(),
        'incorrectIds': _incorrectIds.toList(),
        'nextReviewAtIso': _nextReviewAtIso,
        'memoryStates': {
          for (final e in _memoryStates.entries) e.key: e.value.toJson(),
        },
        'dirtyQuestionStateIds': _dirtyQuestionStateIds.toList(),
        'sm2CloudMigrated': _sm2CloudMigrated,
        'lastSubjectPracticeIso': {
          for (final e in _lastSubjectPracticeIso.entries) e.key.name: e.value,
        },
        'sessions': _sessions.take(40).map((s) => s.toJson()).toList(),
        'attemptStats': {
          for (final e in _attemptStats.entries) e.key: e.value.toJson(),
        },
        'inProgressDraft': _inProgressDraft?.toJson(),
        'subjectCorrect': {
          for (final e in _subjectCorrect.entries) e.key.name: e.value,
        },
        'subjectAttempted': {
          for (final e in _subjectAttempted.entries) e.key.name: e.value,
        },
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {
      // Ignore storage errors in non-persistent environments
    }
  }

  void _touchDailyStreak() {
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final todayYmd = _formatYmd(today);
    _studyDatesYmd.add(todayYmd);

    if (_lastStudyDateYmd == todayYmd) {
      if (_streakDays == 0) _streakDays = 1;
      if (_streakDays > _bestStreakDays) _bestStreakDays = _streakDays;
      return;
    }

    final last = _parseYmd(_lastStudyDateYmd);
    if (last != null && today.difference(last).inDays == 1) {
      _streakDays++;
    } else {
      _streakDays = 1;
    }
    if (_streakDays > _bestStreakDays) {
      _bestStreakDays = _streakDays;
    }
    _lastStudyDateYmd = todayYmd;
  }

  bool _isNetworkError(Object error) {
    final lower = error.toString().toLowerCase();
    return lower.contains('socket') ||
        lower.contains('host lookup') ||
        lower.contains('network') ||
        lower.contains('timed out') ||
        lower.contains('timeout') ||
        lower.contains('clientexception') ||
        lower.contains('failed to fetch') ||
        lower.contains('xmlhttprequest') ||
        lower.contains('offline') ||
        lower.contains('connection');
  }

  /// Marks a background cloud write as failed, immediately flipping offline
  /// state & starting the 15-second auto-reconnect timer on network drops.
  void _markSyncFailed(Object error) {
    if (_isDisposed) return;
    _hasPendingSync = true;
    _lastSyncError = error.toString();
    if (_isNetworkError(error)) {
      _isOffline = true;
      _syncOfflineReconnectTimer();
    }
    _scheduleSaveToStorage();
    notifyListeners();
  }

  void _syncProfileInBackground() {
    if (!_sync.isSignedIn || _isPreviewMode) return;
    unawaited(
      _upsertCurrentProfile().catchError((Object e) {
        _markSyncFailed(e);
      }),
    );
  }

  Future<void> completeOnboarding({
    String? learnerName,
    required LptLevel level,
    required String major,
    DateTime? targetExamDate,
    String? educationCourse,
    String? priorityFocus,
    int? dailyQuestionGoal,
    String? studyStyle,
    String? confidenceLevel,
    bool launchStarterWarmup = false,
  }) async {
    if (learnerName != null && learnerName.trim().isNotEmpty) {
      _learnerName = learnerName.trim();
    }
    _level = level;
    _major = major;
    if (targetExamDate != null) _targetExamDate = targetExamDate;
    if (educationCourse != null) _educationCourse = educationCourse;
    if (priorityFocus != null) _priorityFocus = priorityFocus;
    if (dailyQuestionGoal != null) _dailyQuestionGoal = dailyQuestionGoal;
    if (studyStyle != null) _studyStyle = studyStyle;
    if (confidenceLevel != null) _confidenceLevel = confidenceLevel;
    if (launchStarterWarmup) {
      _defaultInstantFeedback = true;
      _pendingStarterWarmup = true;
    }
    _onboardingCompleted = true;
    _accountUserId = _sync.userId ?? _accountUserId;
    await _markSurveyCompletedLocally(
      uid: _accountUserId,
      email: _sync.userEmail ?? _pendingVerificationEmail,
    );
    notifyListeners();
    await _saveToStorage();
    if (_sync.isSignedIn && !_isPreviewMode) {
      try {
        await _upsertCurrentProfile();
      } catch (e) {
        _markSyncFailed(e);
      }
    }
  }

  Future<void> updateProfile({
    String? learnerName,
    LptLevel? level,
    String? major,
    DateTime? targetExamDate,
    bool clearExamDate = false,
  }) async {
    final trackChanged =
        (level != null && level != _level) || (major != null && major != _major);
    if (learnerName != null) _learnerName = learnerName.trim();
    if (level != null) _level = level;
    if (major != null) {
      _major = major;
    } else if (level == LptLevel.elementary &&
        _major != 'Early Childhood Education' &&
        _major != 'Special Needs Education') {
      _major = 'Generalist';
    }
    if (trackChanged) {
      _inProgressDraft = null;
      _pathwayNeedsClarification = false;
      _contentMajorTag = null;
      _cachedModules = null;
      _cachedAllQuestions = null;
      _cachedQuestionsById = null;
      _educationCourse = switch (_major) {
        'Early Childhood Education' => 'BECED',
        'Special Needs Education' => 'BSNED',
        'Physical Education' => 'BPED',
        'Culture and Arts Education' => 'BCAED',
        'TVTEd' => 'BTVTED',
        'Agriculture and Fishery Arts' ||
        'Home Economics' ||
        'Information and Communication Technology' ||
        'Industrial Arts' =>
          'BTLED',
        _ => _level == LptLevel.elementary ? 'BEED' : 'BSED',
      };
      _curriculumCode = '';
    }
    if (clearExamDate) {
      _targetExamDate = null;
    } else if (targetExamDate != null) {
      _targetExamDate = targetExamDate;
    }
    notifyListeners();
    await _saveToStorage();
    _syncProfileInBackground();
  }

  void toggleBookmark(String questionId) {
    if (_bookmarkedIds.contains(questionId)) {
      _bookmarkedIds.remove(questionId);
    } else {
      _bookmarkedIds.add(questionId);
    }
    _dirtyQuestionStateIds.add(questionId);
    notifyListeners();
    _saveToStorage();

    if (_sync.isSignedIn && !_isPreviewMode) {
      final q = allQuestions.firstWhere(
        (item) => item.id == questionId,
        orElse: () => LptContentBank.questions.first,
      );
      unawaited(
        _sync
            .upsertQuestionState(
              questionId: questionId,
              subject: q.subject,
              isBookmarked: _bookmarkedIds.contains(questionId),
              isIncorrect: _incorrectIds.contains(questionId),
              memoryState: _memoryStates[questionId],
            )
            .then((_) {
          _dirtyQuestionStateIds.remove(questionId);
          _saveToStorage();
        }).catchError((Object e) {
          _markSyncFailed(e);
        }),
      );
    } else {
      _hasPendingSync = true;
    }
  }

  void updateModuleProgress(String moduleId, double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    _lastOpenedModuleId = moduleId;
    _moduleProgress[moduleId] = clamped;
    if (clamped > 0) _touchDailyStreak();
    notifyListeners();
    _scheduleSaveToStorage();

    if (_sync.isSignedIn && !_isPreviewMode) {
      _syncProfileInBackground();
      unawaited(
        _sync
            .upsertModuleProgress(
              moduleId: moduleId,
              progress: clamped,
              isSaved: _savedModuleIds.contains(moduleId),
            )
            .catchError((Object e) {
          _markSyncFailed(e);
        }),
      );
    } else if (!_isPreviewMode) {
      _hasPendingSync = true;
    }
  }

  void toggleModuleSaved(String moduleId) {
    if (_savedModuleIds.contains(moduleId)) {
      _savedModuleIds.remove(moduleId);
    } else {
      _savedModuleIds.add(moduleId);
    }
    notifyListeners();
    _scheduleSaveToStorage();

    if (_sync.isSignedIn && !_isPreviewMode) {
      unawaited(
        _sync
            .upsertModuleProgress(
              moduleId: moduleId,
              progress: _moduleProgress[moduleId] ?? 0.0,
              isSaved: _savedModuleIds.contains(moduleId),
            )
            .catchError((Object e) {
          _markSyncFailed(e);
        }),
      );
    } else if (!_isPreviewMode) {
      _hasPendingSync = true;
    }
  }

  /// Records a completed quiz, updates First/Latest/Best stats, schedules
  /// spaced repetition intervals, clears any active draft, and syncs to Supabase.
  QuizAttemptStats recordQuizResult(QuizAttemptResult result) {
    _inProgressDraft = null;
    _drillsCompleted += result.totalItems;
    _touchDailyStreak();

    final now = _now();
    final batchPayloads = <QuestionStateSyncPayload>[];
    for (final q in result.questions) {
      final selected = result.selectedAnswers[q.id];
      final isCorrect = selected == q.correctIndex;
      _subjectAttempted[q.subject] = (_subjectAttempted[q.subject] ?? 0) + 1;

      // SM-2 spaced repetition update per question
      final prevMem = _memoryStates[q.id] ?? QuestionMemoryState(questionId: q.id);
      final updatedMem = prevMem.recordReview(
        isCorrect: isCorrect,
        now: now,
        confidenceLevel: _confidenceLevel,
      );
      _memoryStates[q.id] = updatedMem;
      _dirtyQuestionStateIds.add(q.id);
      _lastSubjectPracticeIso[q.subject] = now.toIso8601String();
      final nextReview = DateTime.tryParse(updatedMem.nextReviewIso ?? '') ??
          now.add(const Duration(days: 1));
      _nextReviewAtIso[q.id] = nextReview.toIso8601String();

      if (isCorrect) {
        _subjectCorrect[q.subject] = (_subjectCorrect[q.subject] ?? 0) + 1;
        _incorrectIds.remove(q.id);
      } else {
        _incorrectIds.add(q.id);
      }

      batchPayloads.add(
        QuestionStateSyncPayload(
          questionId: q.id,
          subject: q.subject,
          isBookmarked: _bookmarkedIds.contains(q.id),
          isIncorrect: _incorrectIds.contains(q.id),
          memoryState: updatedMem,
          nextReviewAt: nextReview,
        ),
      );
    }

    if (_sync.isSignedIn && !_isPreviewMode && batchPayloads.isNotEmpty) {
      final syncedIds = batchPayloads.map((e) => e.questionId).toList();
      unawaited(
        _sync.upsertQuestionStatesBatch(batchPayloads).then((_) {
          _dirtyQuestionStateIds.removeAll(syncedIds);
          _saveToStorage();
        }).catchError((Object e) {
          _markSyncFailed(e);
        }),
      );
    } else if (batchPayloads.isNotEmpty) {
      _hasPendingSync = true;
    }

    final prevStats = _attemptStats[result.quizKey];
    final updatedStats = prevStats == null
        ? QuizAttemptStats(
            quizKey: result.quizKey,
            firstScore: result.scorePercent,
            latestScore: result.scorePercent,
            bestScore: result.scorePercent,
            attemptCount: 1,
          )
        : prevStats.recordNext(result.scorePercent);
    _attemptStats[result.quizKey] = updatedStats;

    final record = QuizSessionRecord(
      id: 'sess_${now.millisecondsSinceEpoch}_${_sessions.length}',
      quizKey: result.quizKey,
      title: result.title,
      timestampIso: now.toIso8601String(),
      totalItems: result.totalItems,
      correctCount: result.correctCount,
      scorePercent: result.scorePercent,
      mode: result.mode,
      subjectName: result.subject?.name,
    );

    _sessions.insert(0, record);
    notifyListeners();
    _saveToStorage();

    if (_sync.isSignedIn && !_isPreviewMode) {
      _syncProfileInBackground();
      unawaited(
        _sync.upsertSession(record).catchError((Object e) {
          _markSyncFailed(e);
        }),
      );
      unawaited(
        _sync.upsertAttemptStats(updatedStats).catchError((Object e) {
          _markSyncFailed(e);
        }),
      );
    }

    return updatedStats;
  }

  Future<void> resetAllProgress({bool resetOnboarding = false}) async {
    _streakDays = 0;
    _bestStreakDays = 0;
    _lastStudyDateYmd = null;
    _studyDatesYmd.clear();
    _drillsCompleted = 0;
    _moduleProgress.clear();
    _moduleScrollOffsets.clear();
    _lastOpenedModuleId = null;
    _savedModuleIds.clear();
    _bookmarkedIds.clear();
    _incorrectIds.clear();
    _nextReviewAtIso.clear();
    _memoryStates.clear();
    _dirtyQuestionStateIds.clear();
    _sm2CloudMigrated = false;
    _lastSubjectPracticeIso.clear();
    _sessions.clear();
    _attemptStats.clear();
    _subjectCorrect.clear();
    _subjectAttempted.clear();
    _inProgressDraft = null;
    if (resetOnboarding) {
      _onboardingCompleted = false;
    _onboardingStage = 0;
    _warmupScoreCorrect = 0;
    _warmupScoreTotal = 5;
    _initialDiagnosticResult = null;
    _showHomeFeatureTour = false;
      _learnerName = '';
    }
    notifyListeners();
    await _saveToStorage();

    if (_sync.isSignedIn && !_isPreviewMode) {
      _pendingCloudReset = true;
      await _saveToStorage();
      unawaited(
        _sync.clearCloudProgress().then((_) async {
          if (_isDisposed) return;
          _pendingCloudReset = false;
          await _saveToStorage();
          _syncProfileInBackground();
        }).catchError((Object e) {
          _markSyncFailed(e);
        }),
      );
    }
  }
}
