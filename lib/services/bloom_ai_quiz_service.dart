import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';

enum BloomAiDrillSource {
  verifiedBank,
  sharedAiCache,
  bloomAiLive,
  hybridMix,
}

class BloomAiQuizResult {
  const BloomAiQuizResult({
    required this.title,
    required this.subtitle,
    required this.questions,
    required this.source,
    this.remainingAiToday,
    this.statusNote,
  });

  final String title;
  final String subtitle;
  final List<LptQuestion> questions;
  final BloomAiDrillSource source;
  final int? remainingAiToday;
  final String? statusNote;
}

/// Hybrid Prompt-to-Quiz engine for Daisies & Drills: Bloom LPT.
///
/// 1. Parses the learner's natural-language prompt (topic keywords, subject hints,
///    difficulty, and item count).
/// 2. Searches the verified offline + published Supabase PRC question bank first
///    (instant, free, zero hallucinations).
/// 3. When signed in & online and the prompt asks for a custom/specific topic not
///    fully covered by the bank (or when AI generation is preferred), invokes the
///    `generate-ai-quiz` Supabase Edge Function (shared cache -> Gemini 2.5 Flash
///    with per-user daily quota).
/// 4. Falls back smoothly to verified bank matches whenever offline, unconfigured,
///    or rate-limited so learners never hit a dead end.
abstract final class BloomAiQuizService {
  static const int dailyFreeAiLimit = 3;

  static const Set<String> _stopWords = {
    'a', 'an', 'the', 'of', 'in', 'on', 'for', 'to', 'and', 'or', 'with',
    'about', 'me', 'my', 'make', 'create', 'give', 'generate', 'quiz', 'drill',
    'test', 'questions', 'question', 'items', 'item', 'practice', 'review',
    'let', 'lpt', 'please', 'some', 'hard', 'easy', 'moderate', 'difficult',
    'board', 'level', 'adaptive', 'situational', 'scenarios', 'scenario',
  };

  /// Returns the user's remaining fresh AI generations for today (defaults to 3).
  static Future<int> fetchRemainingAiQuota() async {
    try {
      final client = Supabase.instance.client;
      final uid = client.auth.currentUser?.id;
      if (uid == null) return dailyFreeAiLimit;
      final now = DateTime.now();
      final ymd =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final rows = await client
          .from('ai_quiz_usage')
          .select('generations_count')
          .eq('user_id', uid)
          .eq('usage_date', ymd)
          .limit(1);
      if (rows.isEmpty) return dailyFreeAiLimit;
      final used = (rows.first['generations_count'] as num?)?.toInt() ?? 0;
      return max(0, dailyFreeAiLimit - used);
    } catch (_) {
      return dailyFreeAiLimit;
    }
  }

  /// Generates a hybrid drill from [rawPrompt], preferring verified PRC bank
  /// matches first and invoking the `generate-ai-quiz` Edge Function for custom
  /// topics when online & signed in.
  static Future<BloomAiQuizResult> generateDrill({
    required BloomAppState appState,
    required String rawPrompt,
    required int count,
    String difficultyPref = 'adaptive', // 'adaptive' | 'easy' | 'moderate' | 'difficult'
  }) async {
    final cleanedPrompt = rawPrompt.trim();
    final safeCount = count.clamp(5, 15);
    final subjectHint = _detectSubjectHint(cleanedPrompt, appState);
    final diffHint = _detectDifficultyHint(cleanedPrompt, difficultyPref);
    final keywords = _extractKeywords(cleanedPrompt);

    // Step 1: Score & gather verified PRC bank matches first (0 AI tokens!)
    final bankMatches = _matchFromVerifiedBank(
      appState: appState,
      keywords: keywords,
      subjectHint: subjectHint,
      difficultyHint: diffHint,
      limit: safeCount,
    );

    final strongMatches =
        bankMatches.where((m) => m.score >= 3).map((m) => m.question).toList();
    final titleLabel = cleanedPrompt.length > 42
        ? '${cleanedPrompt.substring(0, 39)}...'
        : cleanedPrompt;

    // If our verified PRC bank already has a full set of strong topic matches,
    // serve them immediately for free with zero AI latency!
    if (strongMatches.length >= safeCount) {
      return BloomAiQuizResult(
        title: titleLabel,
        subtitle: 'Verified PRC Bank • ${appState.trackSummary}',
        questions: strongMatches.take(safeCount).toList(growable: false),
        source: BloomAiDrillSource.verifiedBank,
        statusNote: 'Matched $safeCount verified PRC items from your bank.',
      );
    }

    // Step 2: Online Hybrid — call `generate-ai-quiz` Edge Function (Cache -> Gemini)
    if (appState.isSignedIn && !appState.isOffline && !appState.isPreviewMode) {
      final edgeRes = await _invokeAiEdgeFunction(
        prompt: cleanedPrompt,
        count: safeCount,
        difficulty: diffHint?.name ?? 'moderate',
        trackSummary: appState.trackSummary,
        majorTag: appState.cmsMajorTag ?? appState.major,
        subjectHint: subjectHint?.name,
      );

      if (edgeRes != null && edgeRes.questions.isNotEmpty) {
        final combined = <LptQuestion>[];
        final seenPrompts = <String>{};

        // Mix any strong verified matches first, then fill with AI items
        for (final q in strongMatches) {
          if (combined.length >= safeCount) break;
          if (seenPrompts.add(q.prompt.trim().toLowerCase())) {
            combined.add(q);
          }
        }
        for (final q in edgeRes.questions) {
          if (combined.length >= safeCount) break;
          if (seenPrompts.add(q.prompt.trim().toLowerCase())) {
            combined.add(q);
          }
        }

        if (combined.isNotEmpty) {
          final isHybrid = strongMatches.isNotEmpty &&
              combined.length > strongMatches.length;
          final source = isHybrid
              ? BloomAiDrillSource.hybridMix
              : (edgeRes.fromCache
                  ? BloomAiDrillSource.sharedAiCache
                  : BloomAiDrillSource.bloomAiLive);
          final subPrefix = switch (source) {
            BloomAiDrillSource.sharedAiCache => 'Shared AI Cache',
            BloomAiDrillSource.bloomAiLive => 'AI-Generated Practice',
            BloomAiDrillSource.hybridMix => 'Hybrid: Verified + Bloom AI',
            BloomAiDrillSource.verifiedBank => 'Verified PRC Bank',
          };
          return BloomAiQuizResult(
            title: titleLabel,
            subtitle: '$subPrefix • ${appState.trackSummary}',
            questions: combined,
            source: source,
            remainingAiToday: edgeRes.remainingToday,
            statusNote: edgeRes.note,
          );
        }
      }
    }

    // Step 3: Graceful Offline / Fallback — best bank matches + adaptive fill
    final fallbackQs = <LptQuestion>[
      for (final m in bankMatches) m.question,
    ];
    if (fallbackQs.length < safeCount) {
      final seen = fallbackQs.map((q) => q.id).toSet();
      final adaptivePool = appState.buildAdaptiveDrill(
        subject: subjectHint,
        count: safeCount * 2,
      );
      for (final q in adaptivePool) {
        if (fallbackQs.length >= safeCount) break;
        if (seen.add(q.id)) fallbackQs.add(q);
      }
    }

    return BloomAiQuizResult(
      title: titleLabel,
      subtitle: 'Smart-Matched PRC Bank • ${appState.trackSummary}',
      questions: fallbackQs.take(safeCount).toList(growable: false),
      source: BloomAiDrillSource.verifiedBank,
      statusNote: appState.isOffline
          ? 'Offline mode — matched from your local PRC bank.'
          : 'Matched from your verified PRC question bank.',
    );
  }

  static LptSubject? _detectSubjectHint(String prompt, BloomAppState state) {
    final lower = prompt.toLowerCase();
    if (lower.contains('profed') ||
        lower.contains('prof ed') ||
        lower.contains('pedagogy') ||
        lower.contains('curriculum') ||
        lower.contains('assessment') ||
        lower.contains('piaget') ||
        lower.contains('vygotsky') ||
        lower.contains('kohlberg') ||
        lower.contains('erikson') ||
        lower.contains('ra 7836') ||
        lower.contains('ra 4670') ||
        lower.contains('magna carta') ||
        lower.contains('ppst') ||
        lower.contains('field study')) {
      return LptSubject.profEd;
    }
    if (lower.contains('gened') ||
        lower.contains('gen ed') ||
        lower.contains('general education') ||
        lower.contains('rizal') ||
        lower.contains('constitution') ||
        lower.contains('subject-verb')) {
      return LptSubject.genEd;
    }
    if (lower.contains('major') || lower.contains('specialization')) {
      return state.activeSubjects.contains(LptSubject.specialization)
          ? LptSubject.specialization
          : null;
    }
    final majorLower = (state.cmsMajorTag ?? state.major).toLowerCase();
    if (majorLower.isNotEmpty &&
        majorLower != 'generalist' &&
        lower.contains(majorLower) &&
        state.activeSubjects.contains(LptSubject.specialization)) {
      return LptSubject.specialization;
    }
    return null;
  }

  static QuestionDifficulty? _detectDifficultyHint(
    String prompt,
    String pref,
  ) {
    if (pref == 'easy') return QuestionDifficulty.easy;
    if (pref == 'moderate') return QuestionDifficulty.moderate;
    if (pref == 'difficult') return QuestionDifficulty.difficult;
    final lower = prompt.toLowerCase();
    if (lower.contains('easy') || lower.contains('foundational') || lower.contains('basic')) {
      return QuestionDifficulty.easy;
    }
    if (lower.contains('hard') ||
        lower.contains('difficult') ||
        lower.contains('board-level') ||
        lower.contains('board level') ||
        lower.contains('challenging')) {
      return QuestionDifficulty.difficult;
    }
    return null;
  }

  static final RegExp _nonAlnumRe = RegExp(r'[^a-z0-9\s]');
  static final RegExp _whitespaceRe = RegExp(r'\s+');

  static List<String> _extractKeywords(String prompt) {
    return prompt
        .toLowerCase()
        .replaceAll(_nonAlnumRe, ' ')
        .split(_whitespaceRe)
        .where((w) => w.length >= 2 && !_stopWords.contains(w))
        .toSet()
        .toList(growable: false);
  }

  static List<({LptQuestion question, int score})> _matchFromVerifiedBank({
    required BloomAppState appState,
    required List<String> keywords,
    required LptSubject? subjectHint,
    required QuestionDifficulty? difficultyHint,
    required int limit,
  }) {
    final pool = subjectHint != null
        ? appState.questionsForSubject(subjectHint)
        : appState.allQuestions;
    final scored = <({LptQuestion question, int score})>[];

    for (final q in pool) {
      var score = 0;
      final topicLow = q.topic.toLowerCase();
      final subLow = q.subCategory.toLowerCase();
      final promptLow = q.prompt.toLowerCase();
      final rationaleLow = q.rationale.toLowerCase();

      for (final kw in keywords) {
        if (topicLow.contains(kw)) score += 4;
        if (subLow.contains(kw)) score += 3;
        if (promptLow.contains(kw)) score += 2;
        if (rationaleLow.contains(kw)) score += 1;
      }
      if (difficultyHint != null && q.difficulty == difficultyHint) {
        score += 1;
      }
      if (score > 0) {
        scored.add((question: q, score: score));
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(limit).toList(growable: false);
  }

  static Future<
      ({
        List<LptQuestion> questions,
        bool fromCache,
        int? remainingToday,
        String? note,
      })?> _invokeAiEdgeFunction({
    required String prompt,
    required int count,
    required String difficulty,
    required String trackSummary,
    required String majorTag,
    String? subjectHint,
  }) async {
    try {
      final client = Supabase.instance.client;
      final res = await client.functions
          .invoke(
            'generate-ai-quiz',
            body: {
              'prompt': prompt,
              'count': count,
              'difficulty': difficulty,
              'track_summary': trackSummary,
              'major_tag': majorTag,
              'subject_hint': subjectHint,
            },
          )
          .timeout(const Duration(seconds: 14));

      final data = res.data;
      if (data is! Map) return null;
      final rawList = data['questions'];
      if (rawList is! List || rawList.isEmpty) return null;

      final parsed = <LptQuestion>[];
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      for (var i = 0; i < rawList.length; i++) {
        final item = rawList[i];
        if (item is! Map) continue;
        final choicesRaw = item['choices'];
        if (choicesRaw is! List || choicesRaw.length != 4) continue;
        final choices = choicesRaw.map((c) => c.toString().trim()).toList();
        if (choices.any((c) => c.isEmpty)) continue;

        final promptText = (item['prompt'] ?? '').toString().trim();
        final rationaleText = (item['rationale'] ?? '').toString().trim();
        if (promptText.isEmpty || rationaleText.isEmpty) continue;

        final correctIdx = ((item['correct_index'] as num?)?.toInt() ?? 0)
            .clamp(0, 3);
        final subjStr = (item['subject_name'] ?? subjectHint ?? 'profEd')
            .toString();
        final subj = LptSubject.values.firstWhere(
          (s) => s.name == subjStr,
          orElse: () => LptSubject.profEd,
        );
        final bloomStr = (item['bloom_level'] ?? 'apply').toString().toLowerCase();
        final bloom = BloomLevel.values.firstWhere(
          (b) => b.name == bloomStr,
          orElse: () => BloomLevel.apply,
        );
        final diffStr = (item['difficulty'] ?? difficulty).toString().toLowerCase();
        final diff = QuestionDifficulty.values.firstWhere(
          (d) => d.name == diffStr,
          orElse: () => QuestionDifficulty.moderate,
        );

        parsed.add(
          LptQuestion(
            id: 'ai_${nowMs}_$i',
            subject: subj,
            subCategory: (item['sub_category'] ?? 'AI-Generated Practice')
                .toString()
                .trim(),
            majorTag: subj == LptSubject.specialization ? majorTag : null,
            topic: (item['topic'] ?? 'Bloom AI Custom Drill').toString().trim(),
            bloomLevel: bloom,
            difficultyOverride: diff,
            prompt: promptText,
            choices: choices,
            correctIndex: correctIdx,
            rationale: rationaleText,
            source: 'Bloom AI (Practice)',
          ),
        );
      }

      if (parsed.isEmpty) return null;
      return (
        questions: parsed,
        fromCache: data['source'] == 'cache',
        remainingToday: (data['remaining_today'] as num?)?.toInt(),
        note: data['message']?.toString(),
      );
    } catch (_) {
      return null;
    }
  }
}
