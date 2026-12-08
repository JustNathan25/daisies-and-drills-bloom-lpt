import 'package:bloom_lpt/models/bloom_models.dart';
import 'package:bloom_lpt/services/supabase_sync_service.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeSingleDeviceSyncService extends SupabaseSyncService {
  bool fakeSignedIn = false;
  String? fakeUserId;
  String? remoteActiveSessionId;
  bool simulateOfflineFetch = false;

  int claimCalls = 0;
  int signOutCalls = 0;
  bool? lastSignOutLocalOnly;
  void Function(String remoteSessionId)? realtimeCallback;

  @override
  bool get isSignedIn => fakeSignedIn;

  @override
  String? get userId => fakeSignedIn ? fakeUserId : null;

  @override
  String? get userEmail => fakeSignedIn ? 'learner@example.com' : null;

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    fakeSignedIn = true;
    fakeUserId = 'user-123';
    return AuthResponse();
  }

  @override
  Future<void> signOut({bool localOnly = true}) async {
    signOutCalls++;
    lastSignOutLocalOnly = localOnly;
    fakeSignedIn = false;
  }

  @override
  Future<void> claimSingleDeviceSession(String sessionId) async {
    claimCalls++;
    remoteActiveSessionId = sessionId;
  }

  @override
  Future<String?> fetchActiveSessionId() async {
    if (simulateOfflineFetch) return null;
    return remoteActiveSessionId;
  }

  @override
  RealtimeChannel? subscribeToActiveSessionChanges({
    required void Function(String remoteSessionId) onSessionChanged,
  }) {
    realtimeCallback = onSessionChanged;
    return null;
  }

  bool fakeSurveyCompleted = true;
  bool fakeCmsLoaded = true;
  List<LptQuestion> fakeCmsQuestions = const [];

  @override
  Future<CloudUserSnapshot?> pullCloudState() async {
    return CloudUserSnapshot(
      profile: {
        'learner_name': 'Maria',
        'lpt_level': 'secondary',
        'major': 'Mathematics',
        'survey_completed': fakeSurveyCompleted,
        'active_session_id': remoteActiveSessionId,
      },
      cmsQuestions: fakeCmsQuestions,
      cmsQuestionsLoaded: fakeCmsLoaded,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.daisiesanddrills.bloom_lpt/home_widget');
  final reminderCalls = <Map<String, dynamic>>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    reminderCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getNotificationPermissionStatus') return 'granted';
      if (call.method == 'scheduleDailyReminder') {
        reminderCalls.add(
          Map<String, dynamic>.from((call.arguments as Map?) ?? const {}),
        );
        return true;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('Sign-in claims single-device session; displacement signs out locally and cancels reminder',
      () async {
    final fakeSync = _FakeSingleDeviceSyncService();
    final state = BloomAppState(syncService: fakeSync);
    await state.loadFromStorage();

    await state.signInWithEmail(
      email: 'learner@example.com',
      password: 'Password1!',
    );

    expect(fakeSync.claimCalls, 1);
    expect(state.localDeviceSessionId, isNotNull);
    expect(fakeSync.remoteActiveSessionId, state.localDeviceSessionId);
    expect(state.sessionDisplacedNotice, isNull);

    // Enable daily reminder on Device A
    await state.setStudyRemindersEnabled(true);
    expect(reminderCalls.last['enabled'], isTrue);

    // Still valid when remote token matches local token
    final stillValid = await state.verifySingleDeviceSession();
    expect(stillValid, isTrue);
    expect(fakeSync.isSignedIn, isTrue);

    // Offline fetch returning null must NOT kick out an active session
    fakeSync.simulateOfflineFetch = true;
    expect(await state.verifySingleDeviceSession(), isTrue);
    expect(fakeSync.isSignedIn, isTrue);
    fakeSync.simulateOfflineFetch = false;

    // Device B logs into the same account and overwrites active_session_id
    fakeSync.remoteActiveSessionId = 'device-b-session-token';
    final validAfterDisplacement = await state.verifySingleDeviceSession();

    expect(validAfterDisplacement, isFalse);
    expect(fakeSync.isSignedIn, isFalse);
    expect(fakeSync.lastSignOutLocalOnly, isTrue);
    expect(
      state.sessionDisplacedNotice,
      contains('logged in on another device'),
    );
    // Native reminder alarm must be cancelled on sign-out
    expect(reminderCalls.last['enabled'], isFalse);
  });

  test('updateProfile syncs educationCourse and clears curriculumCode on track switch',
      () async {
    final state = BloomAppState(syncService: _FakeSingleDeviceSyncService());
    await state.loadFromStorage();

    await state.saveOnboardingCheckpoint(
      stage: 3,
      educationCourse: 'BECED',
      curriculumCode: '',
      level: LptLevel.elementary,
      major: 'Early Childhood Education',
    );
    expect(state.educationCourse, 'BECED');

    await state.updateProfile(level: LptLevel.secondary, major: 'Mathematics');
    expect(state.educationCourse, 'BSED');
    expect(state.curriculumCode, '');

    await state.updateProfile(level: LptLevel.elementary);
    expect(state.educationCourse, 'BEED');
    expect(state.curriculumCode, '');
  });

  test('Admin-created learner with survey_completed=false enters onboarding on first sign-in',
      () async {
    final fakeSync = _FakeSingleDeviceSyncService()
      ..fakeSurveyCompleted = false;
    final state = BloomAppState(syncService: fakeSync);
    await state.loadFromStorage();

    await state.signInWithEmail(
      email: 'newlearner@example.com',
      password: 'Password1!',
    );

    expect(state.onboardingCompleted, isFalse);
  });

  test('Empty CMS fetch clears previously cached remote CMS questions',
      () async {
    final fakeSync = _FakeSingleDeviceSyncService()
      ..fakeCmsLoaded = true
      ..fakeCmsQuestions = [
        LptQuestion.fromCmsJson({
          'id': 'cms_old_1',
          'subject_name': 'profEd',
          'sub_category': 'Assessment',
          'topic': 'Old Cached Item',
          'bloom_level': 'apply',
          'difficulty': 'moderate',
          'prompt': 'Old cached question prompt text',
          'choices': ['A', 'B', 'C', 'D'],
          'correct_index': 0,
          'rationale': 'Old rationale',
        }),
      ];
    final state = BloomAppState(syncService: fakeSync);
    await state.loadFromStorage();
    await state.signInWithEmail(
      email: 'learner@example.com',
      password: 'Password1!',
    );
    expect(state.allQuestions.any((q) => q.id == 'cms_old_1'), isTrue);

    // Admin clears all CMS questions -> next sync must clear stale cache
    fakeSync.fakeCmsQuestions = const [];
    await state.syncWithCloud();
    expect(state.allQuestions.any((q) => q.id == 'cms_old_1'), isFalse);
  });
}
