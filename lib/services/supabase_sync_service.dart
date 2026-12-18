import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bloom_models.dart';
import 'lpt_study_algorithm.dart';
import 'secure_supabase_storage.dart';

/// Complete payload for upserting a single question's state + SM-2 memory fields
/// into `public.user_question_states`.
class QuestionStateSyncPayload {
  const QuestionStateSyncPayload({
    required this.questionId,
    required this.subject,
    required this.isBookmarked,
    required this.isIncorrect,
    this.memoryState,
    this.nextReviewAt,
  });

  final String questionId;
  final LptSubject subject;
  final bool isBookmarked;
  final bool isIncorrect;
  final QuestionMemoryState? memoryState;
  final DateTime? nextReviewAt;

  Map<String, dynamic> toUpsertRow(String userId) {
    final mem = memoryState;
    final nextIso =
        mem?.nextReviewIso ?? nextReviewAt?.toUtc().toIso8601String();
    final updatedIso =
        mem?.updatedAtIso ?? DateTime.now().toUtc().toIso8601String();

    return {
      'user_id': userId,
      'question_id': questionId,
      'subject_name': subject.name,
      'is_bookmarked': isBookmarked,
      'is_incorrect': isIncorrect,
      'repetitions': mem?.repetitions ?? 0,
      'interval_days': mem?.intervalDays ?? 0,
      'ease_factor': (mem?.easeFactor ?? 2.5).clamp(1.3, 3.0),
      'lapses': mem?.lapses ?? 0,
      'last_attempt_at': mem?.lastAttemptIso,
      'next_review_at': nextIso,
      'updated_at': updatedIso,
    };
  }
}

class CloudUserSnapshot {
  const CloudUserSnapshot({
    this.profile,
    this.sessions = const [],
    this.questionStates = const [],
    this.moduleProgress = const [],
    this.attemptStats = const [],
    this.cmsQuestions = const [],
    this.cmsQuestionsLoaded = false,
  });

  final Map<String, dynamic>? profile;
  final List<Map<String, dynamic>> sessions;
  final List<Map<String, dynamic>> questionStates;
  final List<Map<String, dynamic>> moduleProgress;
  final List<Map<String, dynamic>> attemptStats;
  final List<LptQuestion> cmsQuestions;
  final bool cmsQuestionsLoaded;

  bool get hasAnyData =>
      profile != null ||
      sessions.isNotEmpty ||
      questionStates.isNotEmpty ||
      moduleProgress.isNotEmpty ||
      attemptStats.isNotEmpty;
}

/// Handles Supabase Auth (Email/Password + OTP), CMS question fetching,
/// and deduplicated offline-first cloud sync for Daisies&Drills: Bloom LPT.
class SupabaseSyncService {
  static bool _initialized = false;
  static bool get isInitialized => _initialized;
  static final SecureSupabaseLocalStorage _secureStorage =
      SecureSupabaseLocalStorage();
  static final RegExp _safeMajorTagRegex = RegExp(r'[^A-Za-z0-9\s/&-]+');

  static Future<void> initialize({
    required String url,
    required String publishableKey,
  }) async {
    if (_initialized) return;
    await Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
      authOptions: FlutterAuthClientOptions(
        localStorage: _secureStorage,
      ),
    );
    _initialized = true;
  }

  SupabaseClient? get _client => _initialized ? Supabase.instance.client : null;

  User? get currentUser => _client?.auth.currentUser;

  bool get isSignedIn => currentUser != null;

  /// Verifies directly with Supabase Auth server that the currently signed-in
  /// account has not been deleted, permanently banned, or temporarily suspended.
  /// Returns `true` when valid or when unreachable/offline so offline study is
  /// never interrupted; returns `false` only on confirmed auth revocation.
  Future<bool> verifyActiveAccount() async {
    final client = _client;
    if (client == null || currentUser == null) return true;
    try {
      final res = await client.auth.getUser();
      return res.user != null;
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      final code = e.statusCode ?? '';
      if (code == '401' ||
          code == '403' ||
          msg.contains('banned') ||
          msg.contains('not found') ||
          msg.contains('invalid jwt') ||
          msg.contains('session') ||
          msg.contains('user from sub claim')) {
        return false;
      }
      return true;
    } catch (_) {
      // Network/offline error — keep offline session intact
      return true;
    }
  }

  String? get userId => currentUser?.id;

  String? get userEmail => currentUser?.email;

  /// Full name registered via Email Sign-Up metadata or Google OAuth.
  String? get userFullName {
    final meta = currentUser?.userMetadata;
    if (meta == null) return null;
    final raw = (meta['full_name'] ?? meta['name']) as String?;
    final trimmed = raw?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  Stream<AuthState>? get authStateChanges => _client?.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    final trimmedName = fullName?.trim();
    return client.auth.signUp(
      email: email.trim(),
      password: password,
      data: (trimmedName != null && trimmedName.isNotEmpty)
          ? {'full_name': trimmedName, 'name': trimmedName}
          : null,
    );
  }

  Future<AuthResponse> verifySignupOtp({
    required String email,
    required String token,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    return client.auth.verifyOTP(
      type: OtpType.signup,
      email: email.trim(),
      token: token.trim(),
    );
  }

  Future<void> resendSignupOtp({required String email}) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    await client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    return client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> resetPasswordForEmail({required String email}) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    await client.auth.resetPasswordForEmail(email.trim());
  }

  Future<bool> signInWithGoogle() async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    return client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : 'io.supabase.bloomlpt://login-callback/',
    );
  }

  Future<void> signOut({bool localOnly = true}) async {
    try {
      final client = _client;
      if (client != null) {
        await client.auth.signOut(
          scope: localOnly ? SignOutScope.local : SignOutScope.global,
        );
      }
    } finally {
      await _secureStorage.removePersistedSession();
    }
  }

  /// Claims this device as the sole active session for the signed-in account:
  /// 1) Revokes refresh tokens on all other devices via SignOutScope.others.
  /// 2) Records [sessionId] in `public.user_profiles.active_session_id` so
  ///    older devices detect displacement immediately (via Realtime or next sync).
  Future<void> claimSingleDeviceSession(String sessionId) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null || sessionId.isEmpty) return;
    try {
      await client.auth.signOut(scope: SignOutScope.others);
    } catch (_) {
      // Non-fatal if network hiccups; active_session_id still enforces displacement.
    }
    try {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      await client.from('user_profiles').upsert(
        {
          'user_id': user.id,
          'active_session_id': sessionId,
          'active_session_updated_at': nowIso,
          'updated_at': nowIso,
        },
        onConflict: 'user_id',
      );
    } catch (_) {
      // Will retry on next online sync.
    }
  }

  /// Fetches the currently active device session token for this account.
  /// Returns `null` when offline/unreachable or if no session token is set yet.
  Future<String?> fetchActiveSessionId() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;
    try {
      final rows = await client
          .from('user_profiles')
          .select('active_session_id')
          .eq('user_id', user.id)
          .limit(1);
      if (rows.isEmpty) return null;
      final raw = rows.first['active_session_id'] as String?;
      return (raw != null && raw.trim().isNotEmpty) ? raw.trim() : null;
    } catch (_) {
      return null;
    }
  }

  /// Subscribes to Realtime updates on `public.user_profiles` for the signed-in
  /// user so an online device is signed out immediately if another device logs in.
  RealtimeChannel? subscribeToActiveSessionChanges({
    required void Function(String remoteSessionId) onSessionChanged,
  }) {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;
    try {
      final channel = client.channel('bloom_active_session_${user.id}');
      channel
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'user_profiles',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: user.id,
            ),
            callback: (payload) {
              final raw = payload.newRecord['active_session_id'] as String?;
              if (raw != null && raw.trim().isNotEmpty) {
                onSessionChanged(raw.trim());
              }
            },
          )
          .subscribe();
      return channel;
    } catch (_) {
      return null;
    }
  }

  Future<void> unsubscribeChannel(RealtimeChannel? channel) async {
    final client = _client;
    if (client == null || channel == null) return;
    try {
      await client.removeChannel(channel);
    } catch (_) {}
  }

  Future<({bool loaded, List<LptQuestion> questions})>
      _fetchPublishedCmsQuestionsResult({
    LptLevel? level,
    String? major,
  }) async {
    final client = _client;
    if (client == null || !isSignedIn) {
      return (loaded: false, questions: const <LptQuestion>[]);
    }
    try {
      const pageSize = 1000;
      final collected = <LptQuestion>[];
      var from = 0;

      while (true) {
        var query = client
            .from('lpt_questions')
            .select()
            .eq('review_status', 'published');
        // Download universal core (major_tag IS NULL) plus ONLY the learner's
        // exact specialization across all 17 PRC pathways (including BECEd & BSNEd).
        final normalizedMajor = major?.trim() ?? '';
        final hasDedicatedMajor = normalizedMajor.isNotEmpty &&
            normalizedMajor != 'Generalist' &&
            normalizedMajor != 'Pending Clarification' &&
            normalizedMajor != 'No Specialization / Other';
        if (!hasDedicatedMajor) {
          query = query.isFilter('major_tag', null);
        } else {
          // Strip characters that could alter PostgREST .or() filter syntax
          final sanitized =
              normalizedMajor.replaceAll(_safeMajorTagRegex, '').trim();
          if (sanitized.isNotEmpty) {
            query = query.or('major_tag.is.null,major_tag.eq."$sanitized"');
          } else {
            query = query.isFilter('major_tag', null);
          }
        }
        final rows = await query.range(from, from + pageSize - 1);
        if (rows.isEmpty) break;
        collected.addAll(
          rows.map((r) => LptQuestion.fromCmsJson(Map<String, dynamic>.from(r))),
        );
        if (rows.length < pageSize) break;
        from += pageSize;
      }
      return (
        loaded: true,
        questions: List<LptQuestion>.unmodifiable(collected),
      );
    } catch (_) {
      return (loaded: false, questions: const <LptQuestion>[]);
    }
  }

  Future<List<LptQuestion>> fetchPublishedCmsQuestions({
    LptLevel? level,
    String? major,
  }) async {
    final res = await _fetchPublishedCmsQuestionsResult(
      level: level,
      major: major,
    );
    return res.questions;
  }

  Future<CloudUserSnapshot?> pullCloudState() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;

    final profileRows = await client
        .from('user_profiles')
        .select()
        .eq('user_id', user.id)
        .limit(1);

    final sessionRows = await client
        .from('user_quiz_sessions')
        .select()
        .eq('user_id', user.id)
        .order('completed_at', ascending: false)
        .limit(40);

    final questionRows = await client
        .from('user_question_states')
        .select()
        .eq('user_id', user.id);

    final moduleRows = await client
        .from('user_module_progress')
        .select()
        .eq('user_id', user.id);

    final attemptRows = await client
        .from('user_quiz_attempt_stats')
        .select()
        .eq('user_id', user.id);

    final profile = profileRows.isNotEmpty
        ? Map<String, dynamic>.from(profileRows.first)
        : null;
    final profileLevel = LptLevel.values.firstWhere(
      (l) => l.name == (profile?['lpt_level'] as String?),
      orElse: () => LptLevel.secondary,
    );
    final profileMajor = profile?['major'] as String?;

    final cmsResult = await _fetchPublishedCmsQuestionsResult(
      level: profileLevel,
      major: profileMajor,
    );

    return CloudUserSnapshot(
      profile: profile,
      sessions: sessionRows.map((e) => Map<String, dynamic>.from(e)).toList(),
      questionStates:
          questionRows.map((e) => Map<String, dynamic>.from(e)).toList(),
      moduleProgress:
          moduleRows.map((e) => Map<String, dynamic>.from(e)).toList(),
      attemptStats:
          attemptRows.map((e) => Map<String, dynamic>.from(e)).toList(),
      cmsQuestions: cmsResult.questions,
      cmsQuestionsLoaded: cmsResult.loaded,
    );
  }

  static String? _sanitizeCloudPhoto(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (trimmed.startsWith('data:image/') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('http://')) {
      return trimmed;
    }
    return null;
  }

  /// Uploads a cropped profile or cover PNG to the `profile-media` Supabase
  /// Storage bucket under `<user_id>/<avatar|cover>.png` and returns its
  /// cache-busted public URL, or `null` when offline / not signed in.
  Future<String?> uploadProfileMedia({
    required Uint8List bytes,
    required bool isCover,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null || bytes.isEmpty) return null;
    try {
      final fileName = isCover ? 'cover.png' : 'avatar.png';
      final objectPath = '${user.id}/$fileName';
      await client.storage.from('profile-media').uploadBinary(
            objectPath,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/png',
              cacheControl: '3600',
              upsert: true,
            ),
          );
      final publicUrl =
          client.storage.from('profile-media').getPublicUrl(objectPath);
      final bust = DateTime.now().millisecondsSinceEpoch;
      return '$publicUrl?v=$bust';
    } catch (_) {
      return null;
    }
  }

  Future<void> upsertProfile({
    required String learnerName,
    required LptLevel level,
    required String major,
    required DateTime? targetExamDate,
    required int streakDays,
    required int bestStreakDays,
    required String? lastStudyDateYmd,
    required List<String> studyDates,
    required int drillsCompleted,
    required bool surveyCompleted,
    required String educationCourse,
    required String priorityFocus,
    required int dailyQuestionGoal,
    required String studyStyle,
    required String confidenceLevel,
    String profileBio = '',
    List<String> featuredMilestones = const [],
    Map<String, String> moduleNotes = const {},
    bool starterChecklistSkipped = false,
    String? profilePhotoUrl,
    String? coverPhotoUrl,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;

    final fallbackDate =
        targetExamDate ?? DateTime.now().add(const Duration(days: 60));
    final examDateStr =
        '${fallbackDate.year}-${fallbackDate.month.toString().padLeft(2, '0')}-${fallbackDate.day.toString().padLeft(2, '0')}';

    await client.from('user_profiles').upsert(
      {
        'user_id': user.id,
        'learner_name': learnerName,
        'lpt_level': level.name,
        'major': major,
        'target_exam_date': examDateStr,
        'streak_days': streakDays,
        'best_streak_days': bestStreakDays,
        'last_study_date': lastStudyDateYmd,
        'study_dates': studyDates,
        'drills_completed': drillsCompleted,
        'survey_completed': surveyCompleted,
        'education_course': educationCourse,
        'priority_focus': priorityFocus,
        'daily_question_goal': dailyQuestionGoal,
        'study_style': studyStyle,
        'confidence_level': confidenceLevel,
        'profile_bio': profileBio.trim(),
        'featured_milestones': featuredMilestones.take(3).toList(),
        'module_notes': moduleNotes,
        'starter_checklist_skipped': starterChecklistSkipped,
        'profile_photo_url': _sanitizeCloudPhoto(profilePhotoUrl),
        'cover_photo_url': _sanitizeCloudPhoto(coverPhotoUrl),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'user_id',
    );
  }

  Future<void> upsertSession(QuizSessionRecord session) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;

    await client.from('user_quiz_sessions').upsert(
      {
        'user_id': user.id,
        'client_session_id': session.id,
        'title': session.title,
        'subject_name': session.subjectName,
        'total_items': session.totalItems,
        'correct_count': session.correctCount,
        'score_percent': session.scorePercent,
        'is_timed_exam': session.isTimedExam,
        'completed_at': session.timestampIso,
      },
      onConflict: 'user_id,client_session_id',
    );
  }

  Future<void> upsertAttemptStats(QuizAttemptStats stats) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;

    await client.from('user_quiz_attempt_stats').upsert({
      'user_id': user.id,
      'quiz_key': stats.quizKey,
      'first_score': stats.firstScore,
      'latest_score': stats.latestScore,
      'best_score': stats.bestScore,
      'attempt_count': stats.attemptCount,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> upsertQuestionState({
    required String questionId,
    required LptSubject subject,
    required bool isBookmarked,
    required bool isIncorrect,
    QuestionMemoryState? memoryState,
    DateTime? nextReviewAt,
  }) async {
    await upsertQuestionStatesBatch([
      QuestionStateSyncPayload(
        questionId: questionId,
        subject: subject,
        isBookmarked: isBookmarked,
        isIncorrect: isIncorrect,
        memoryState: memoryState,
        nextReviewAt: nextReviewAt,
      ),
    ]);
  }

  /// Batch-upserts multiple question states + full SM-2 memory fields in one
  /// Supabase round-trip using the `(user_id, question_id)` primary key.
  Future<void> upsertQuestionStatesBatch(
    List<QuestionStateSyncPayload> items,
  ) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null || items.isEmpty) return;

    final rows = items.map((e) => e.toUpsertRow(user.id)).toList(growable: false);
    await client
        .from('user_question_states')
        .upsert(rows, onConflict: 'user_id,question_id');
  }

  Future<void> upsertModuleProgress({
    required String moduleId,
    required double progress,
    required bool isSaved,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;

    await client.from('user_module_progress').upsert({
      'user_id': user.id,
      'module_id': moduleId,
      'progress': progress,
      'is_saved': isSaved,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> clearCloudProgress() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;

    await client.from('user_quiz_sessions').delete().eq('user_id', user.id);
    await client.from('user_question_states').delete().eq('user_id', user.id);
    await client.from('user_module_progress').delete().eq('user_id', user.id);
    await client
        .from('user_quiz_attempt_stats')
        .delete()
        .eq('user_id', user.id);
  }

  /// Submits a learner's question quality report (typo, wrong key, outdated policy).
  Future<bool> submitQuestionReport({
    required String questionId,
    required String reason,
    String? details,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return false;

    final trimmedDetails = details?.trim();
    await client.from('question_reports').insert({
      'user_id': user.id,
      'question_id': questionId,
      'reason': reason,
      'details':
          (trimmedDetails != null && trimmedDetails.isNotEmpty)
              ? trimmedDetails
              : null,
    });
    return true;
  }

  /// Fetches the live integer count of registered accounts via the hardened
  /// `get_total_learner_count()` RPC (returns null when offline or unavailable).
  Future<int?> fetchTotalLearnerCount() async {
    final client = _client;
    if (client == null) return null;
    try {
      final result = await client
          .rpc('get_total_learner_count')
          .timeout(const Duration(seconds: 3));
      if (result is num) return result.toInt();
      if (result is String) return int.tryParse(result);
      return null;
    } catch (_) {
      return null;
    }
  }
}
