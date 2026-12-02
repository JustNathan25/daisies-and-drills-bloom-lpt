import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bloom_models.dart';

class CloudUserSnapshot {
  const CloudUserSnapshot({
    this.profile,
    this.sessions = const [],
    this.questionStates = const [],
    this.moduleProgress = const [],
    this.attemptStats = const [],
    this.cmsQuestions = const [],
  });

  final Map<String, dynamic>? profile;
  final List<Map<String, dynamic>> sessions;
  final List<Map<String, dynamic>> questionStates;
  final List<Map<String, dynamic>> moduleProgress;
  final List<Map<String, dynamic>> attemptStats;
  final List<LptQuestion> cmsQuestions;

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

  static Future<void> initialize({
    required String url,
    required String publishableKey,
  }) async {
    if (_initialized) return;
    await Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
    );
    _initialized = true;
  }

  SupabaseClient? get _client => _initialized ? Supabase.instance.client : null;

  User? get currentUser => _client?.auth.currentUser;

  bool get isSignedIn => currentUser != null;

  String? get userId => currentUser?.id;

  String? get userEmail => currentUser?.email;

  Stream<AuthState>? get authStateChanges => _client?.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    return client.auth.signUp(
      email: email.trim(),
      password: password,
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
    return client.auth.signInWithOAuth(OAuthProvider.google);
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }

  Future<List<LptQuestion>> fetchPublishedCmsQuestions() async {
    final client = _client;
    if (client == null || !isSignedIn) return const [];
    try {
      final rows = await client
          .from('lpt_questions')
          .select()
          .eq('review_status', 'published');
      return rows
          .map((r) => LptQuestion.fromCmsJson(Map<String, dynamic>.from(r)))
          .toList();
    } catch (_) {
      return const [];
    }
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

    final cmsQuestions = await fetchPublishedCmsQuestions();

    return CloudUserSnapshot(
      profile: profileRows.isNotEmpty
          ? Map<String, dynamic>.from(profileRows.first)
          : null,
      sessions: sessionRows.map((e) => Map<String, dynamic>.from(e)).toList(),
      questionStates:
          questionRows.map((e) => Map<String, dynamic>.from(e)).toList(),
      moduleProgress:
          moduleRows.map((e) => Map<String, dynamic>.from(e)).toList(),
      attemptStats:
          attemptRows.map((e) => Map<String, dynamic>.from(e)).toList(),
      cmsQuestions: cmsQuestions,
    );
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
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;

    final fallbackDate =
        targetExamDate ?? DateTime.now().add(const Duration(days: 60));
    final examDateStr =
        '${fallbackDate.year}-${fallbackDate.month.toString().padLeft(2, '0')}-${fallbackDate.day.toString().padLeft(2, '0')}';

    await client.from('user_profiles').upsert({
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
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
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
    DateTime? nextReviewAt,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;

    await client.from('user_question_states').upsert({
      'user_id': user.id,
      'question_id': questionId,
      'subject_name': subject.name,
      'is_bookmarked': isBookmarked,
      'is_incorrect': isIncorrect,
      'next_review_at': nextReviewAt?.toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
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
}
