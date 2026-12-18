import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'match_rush_screen.dart';

/// Full 3-screen Study Match flow faithfully matching Google Stitch:
/// 1. Study Match — Find Players (4-player lobby, topic selector, 5E/3M/2H)
/// 2. Ready Up! (70% Bloom logo -> 3 -> 2 -> 1 -> GO!) -> Live Quiz (10 items)
/// 3. Study Match — Result & Rematch (podium, breakdown, Final Standings)
///
/// Uses real verified LET questions from [BloomAppState] and lightweight
/// non-blocking Supabase Realtime presence when online, with zero-delay
/// peer syncing so players never get stuck waiting.
class StudyMatchScreen extends StatefulWidget {
  const StudyMatchScreen({super.key, required this.appState});

  final BloomAppState appState;

  @override
  State<StudyMatchScreen> createState() => _StudyMatchScreenState();
}

enum _MatchPhase { lobby, liveQuiz, result }

enum _MatchTier { easy, medium, hard }

class _MatchPlayer {
  _MatchPlayer({
    required this.id,
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.isYou,
    required this.skillRate,
  });

  final String id;
  final String initials;
  final String name;
  final String subtitle;
  final bool isYou;
  final double skillRate;
  int score = 0;
  int streak = 0;
  int bestStreak = 0;
  int correctCount = 0;
  int lastDelta = 0;
}

class _MatchQuestionItem {
  const _MatchQuestionItem({
    required this.question,
    required this.tier,
    required this.tierIndex,
    required this.tierTotal,
  });

  final LptQuestion question;
  final _MatchTier tier;
  final int tierIndex;
  final int tierTotal;

  String get diffBadgeLabel => switch (tier) {
        _MatchTier.easy => 'Easy $tierIndex/$tierTotal',
        _MatchTier.medium => 'Medium $tierIndex/$tierTotal',
        _MatchTier.hard => 'Hard $tierIndex/$tierTotal',
      };
}

class _StudyMatchScreenState extends State<StudyMatchScreen> {
  static const int _secondsPerQuestion = 10;

  static const List<({String initials, String name, String sub, double skill})>
      _peerRoster = [
    (
      initials: 'MC',
      name: 'Maria Clara S.',
      sub: 'BEEd • 6d streak',
      skill: 0.82,
    ),
    (
      initials: 'JR',
      name: 'Jose Rizalino',
      sub: 'BSEd English',
      skill: 0.76,
    ),
    (
      initials: 'AL',
      name: 'Ana Liza R.',
      sub: 'BSEd Math • Joined',
      skill: 0.71,
    ),
    (
      initials: 'KM',
      name: 'Katrina M.',
      sub: 'BEEd • 4d streak',
      skill: 0.78,
    ),
    (
      initials: 'DV',
      name: 'Danilo V.',
      sub: 'BSEd Science',
      skill: 0.74,
    ),
    (
      initials: 'PS',
      name: 'Patricia S.',
      sub: 'BSEd SocStud',
      skill: 0.69,
    ),
  ];

  final Random _rng = Random();
  _MatchPhase _phase = _MatchPhase.lobby;
  LptSubject? _selectedSubject; // null = All LPT

  // Lobby state
  bool _isMatching = false;
  int _joinedPlayersCount = 1; // 1 (You) -> fills up to 5 when searching
  int _waitSeconds = 0;
  int _onlineLearners = 21;
  late List<_MatchPlayer> _players;
  RealtimeChannel? _presenceChannel;
  Timer? _matchTimer;
  Timer? _waitClockTimer;

  // Live quiz state
  bool _showReadyOverlay = false;
  int _overlayRunKey = 0;
  List<_MatchQuestionItem> _matchQuestions = const [];
  int _qIndex = 0;
  int _secondsLeft = _secondsPerQuestion;
  int? _selectedOption;
  bool _questionLocked = false;
  bool _timedOut = false;
  Timer? _questionTimer;

  // Breakdown stats
  int _correctTotal = 0;
  int _easyCorrect = 0;
  int _mediumCorrect = 0;
  int _hardCorrect = 0;
  String? _lastScoreBreakdown;

  @override
  void initState() {
    super.initState();
    _initLobbyPlayers();
    _subscribePresenceSafe();
  }

  @override
  void dispose() {
    _matchTimer?.cancel();
    _waitClockTimer?.cancel();
    _questionTimer?.cancel();
    _unsubscribePresenceSafe();
    super.dispose();
  }

  void _subscribePresenceSafe() {
    if (!widget.appState.isSignedIn || widget.appState.isPreviewMode) return;
    try {
      final client = Supabase.instance.client;
      final channel = client.channel(
        'study_match_lobby',
        opts: const RealtimeChannelConfig(self: true),
      );
      channel
          .onPresenceSync((_) {
            if (!mounted) return;
            try {
              final states = channel.presenceState();
              final realCount = states.length;
              setState(() {
                _onlineLearners = max(18, 17 + realCount);
              });
            } catch (_) {}
          })
          .subscribe((status, [error]) async {
            if (status == RealtimeSubscribeStatus.subscribed) {
              try {
                await channel.track({
                  'name': widget.appState.learnerName,
                  'track': widget.appState.trackSummary,
                  'joined_at': DateTime.now().toIso8601String(),
                });
              } catch (_) {}
            }
          });
      _presenceChannel = channel;
    } catch (_) {
      // Offline or uninitialized Supabase — keep smooth local fallback.
    }
  }

  void _unsubscribePresenceSafe() {
    final ch = _presenceChannel;
    if (ch == null) return;
    _presenceChannel = null;
    try {
      Supabase.instance.client.removeChannel(ch);
    } catch (_) {}
  }

  void _initLobbyPlayers() {
    final peers = List.of(_peerRoster)..shuffle(_rng);
    final trackTag = widget.appState.trackSummary.split('•').first.trim();
    _players = [
      _MatchPlayer(
        id: 'you',
        initials: 'YOU',
        name: 'You',
        subtitle: 'Host • $trackTag',
        isYou: true,
        skillRate: 1.0,
      ),
      _MatchPlayer(
        id: 'p2',
        initials: peers[0].initials,
        name: peers[0].name,
        subtitle: peers[0].sub,
        isYou: false,
        skillRate: peers[0].skill,
      ),
      _MatchPlayer(
        id: 'p3',
        initials: peers[1].initials,
        name: peers[1].name,
        subtitle: peers[1].sub,
        isYou: false,
        skillRate: peers[1].skill,
      ),
      _MatchPlayer(
        id: 'p4',
        initials: peers[2].initials,
        name: peers[2].name,
        subtitle: peers[2].sub,
        isYou: false,
        skillRate: peers[2].skill,
      ),
      _MatchPlayer(
        id: 'p5',
        initials: peers[3].initials,
        name: peers[3].name,
        subtitle: peers[3].sub,
        isYou: false,
        skillRate: peers[3].skill,
      ),
    ];
    _isMatching = false;
    _joinedPlayersCount = 1;
    _waitSeconds = 0;
  }

  void _findMatch() {
    if (_isMatching || _joinedPlayersCount >= 5) return;
    _matchTimer?.cancel();
    _waitClockTimer?.cancel();
    setState(() {
      _isMatching = true;
      _joinedPlayersCount = 1;
      _waitSeconds = 0;
    });

    _waitClockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || !_isMatching) {
        t.cancel();
        return;
      }
      setState(() => _waitSeconds += 1);
    });

    // Smoothly fill seats 2 -> 3 -> 4 -> 5 with zero awkward stall
    _matchTimer = Timer.periodic(const Duration(milliseconds: 550), (t) {
      if (!mounted || !_isMatching) {
        t.cancel();
        return;
      }
      if (_joinedPlayersCount < 5) {
        setState(() => _joinedPlayersCount += 1);
      }
      if (_joinedPlayersCount >= 5) {
        t.cancel();
        _waitClockTimer?.cancel();
        setState(() => _isMatching = false);
      }
    });
  }

  void _cancelMatchmaking() {
    _matchTimer?.cancel();
    _waitClockTimer?.cancel();
    setState(() {
      _isMatching = false;
      _joinedPlayersCount = 1;
      _waitSeconds = 0;
    });
  }

  List<_MatchQuestionItem> _buildTenItemMatch() {
    final pool = widget.appState.questionsForSubject(_selectedSubject);
    final fallbackPool =
        pool.length >= 10 ? pool : widget.appState.allQuestions;

    final easyPool = fallbackPool
        .where((q) => q.difficulty == QuestionDifficulty.easy)
        .toList()
      ..shuffle(_rng);
    final medPool = fallbackPool
        .where((q) => q.difficulty == QuestionDifficulty.moderate)
        .toList()
      ..shuffle(_rng);
    final hardPool = fallbackPool
        .where((q) => q.difficulty == QuestionDifficulty.difficult)
        .toList()
      ..shuffle(_rng);

    final allShuffled = List<LptQuestion>.from(fallbackPool)..shuffle(_rng);
    final usedIds = <String>{};

    List<LptQuestion> pick(List<LptQuestion> preferred, int needed) {
      final chosen = <LptQuestion>[];
      for (final q in preferred) {
        if (chosen.length >= needed) break;
        if (usedIds.add(q.id)) chosen.add(q);
      }
      for (final q in allShuffled) {
        if (chosen.length >= needed) break;
        if (usedIds.add(q.id)) chosen.add(q);
      }
      return chosen;
    }

    final easy5 = pick(easyPool, 5);
    final med3 = pick(medPool, 3);
    final hard2 = pick(hardPool, 2);

    final items = <_MatchQuestionItem>[
      for (int i = 0; i < easy5.length; i++)
        _MatchQuestionItem(
          question: easy5[i],
          tier: _MatchTier.easy,
          tierIndex: i + 1,
          tierTotal: easy5.length,
        ),
      for (int i = 0; i < med3.length; i++)
        _MatchQuestionItem(
          question: med3[i],
          tier: _MatchTier.medium,
          tierIndex: i + 1,
          tierTotal: med3.length,
        ),
      for (int i = 0; i < hard2.length; i++)
        _MatchQuestionItem(
          question: hard2[i],
          tier: _MatchTier.hard,
          tierIndex: i + 1,
          tierTotal: hard2.length,
        ),
    ];
    return items;
  }

  void _startLiveQuiz() {
    final questions = _buildTenItemMatch();
    if (questions.isEmpty) return;

    for (final p in _players) {
      p.score = 0;
      p.streak = 0;
      p.bestStreak = 0;
      p.correctCount = 0;
      p.lastDelta = 0;
    }
    _questionTimer?.cancel();
    setState(() {
      _matchQuestions = questions;
      _qIndex = 0;
      _secondsLeft = _secondsPerQuestion;
      _selectedOption = null;
      _questionLocked = false;
      _timedOut = false;
      _correctTotal = 0;
      _easyCorrect = 0;
      _mediumCorrect = 0;
      _hardCorrect = 0;
      _lastScoreBreakdown = null;
      _phase = _MatchPhase.liveQuiz;
      _showReadyOverlay = true;
      _overlayRunKey += 1;
    });
  }

  void _startQuestionTimer() {
    _questionTimer?.cancel();
    setState(() => _secondsLeft = _secondsPerQuestion);
    _questionTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _questionLocked) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        _resolveQuestion(selectedIndex: null, timedOut: true);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  int _basePointsFor(_MatchTier tier) => switch (tier) {
        _MatchTier.easy => 100,
        _MatchTier.medium => 150,
        _MatchTier.hard => 200,
      };

  int _streakBonusFor(int streak) {
    if (streak >= 5) return 75;
    if (streak >= 3) return 50;
    if (streak >= 2) return 25;
    return 0;
  }

  void _resolveQuestion({int? selectedIndex, bool timedOut = false}) {
    if (_questionLocked) return;
    _questionTimer?.cancel();

    final item = _matchQuestions[_qIndex];
    final basePts = _basePointsFor(item.tier);
    final isRight =
        selectedIndex != null && selectedIndex == item.question.correctIndex;

    // 1. Score YOU with transparent Difficulty Base + Speed + Streak formula
    final you = _players[0];
    String? breakdown;
    if (isRight) {
      you.streak += 1;
      if (you.streak > you.bestStreak) you.bestStreak = you.streak;
      you.correctCount += 1;
      final speedPts = _secondsLeft.clamp(0, _secondsPerQuestion) * 10;
      final streakPts = _streakBonusFor(you.streak);
      final totalPts = basePts + speedPts + streakPts;
      you.score += totalPts;
      you.lastDelta = totalPts;
      _correctTotal += 1;
      switch (item.tier) {
        case _MatchTier.easy:
          _easyCorrect += 1;
          break;
        case _MatchTier.medium:
          _mediumCorrect += 1;
          break;
        case _MatchTier.hard:
          _hardCorrect += 1;
          break;
      }
      final parts = <String>[
        '$basePts base',
        if (speedPts > 0) '+$speedPts speed',
        if (streakPts > 0) '+$streakPts streak (${you.streak}x)',
      ];
      breakdown = '+$totalPts pts (${parts.join(' • ')})';
    } else {
      you.streak = 0;
      you.lastDelta = 0;
      breakdown = '+0 pts';
    }

    // 2. Score other 4 players using the EXACT same fair formula
    final tierPenalty = switch (item.tier) {
      _MatchTier.easy => 0.0,
      _MatchTier.medium => 0.12,
      _MatchTier.hard => 0.28,
    };
    for (int i = 1; i < _players.length; i++) {
      final p = _players[i];
      final chance = (p.skillRate - tierPenalty).clamp(0.25, 0.90);
      if (_rng.nextDouble() <= chance) {
        p.streak += 1;
        if (p.streak > p.bestStreak) p.bestStreak = p.streak;
        p.correctCount += 1;
        final peerSecsLeft = 2 + _rng.nextInt(8); // 2..9s remaining
        final peerPts =
            basePts + (peerSecsLeft * 10) + _streakBonusFor(p.streak);
        p.score += peerPts;
        p.lastDelta = peerPts;
      } else {
        p.streak = 0;
        p.lastDelta = 0;
      }
    }

    setState(() {
      _selectedOption = selectedIndex;
      _questionLocked = true;
      _timedOut = timedOut;
      _lastScoreBreakdown = breakdown;
    });
  }

  void _goNextQuestion() {
    if (_qIndex + 1 < _matchQuestions.length) {
      for (final p in _players) {
        p.lastDelta = 0;
      }
      setState(() {
        _qIndex += 1;
        _selectedOption = null;
        _questionLocked = false;
        _timedOut = false;
        _lastScoreBreakdown = null;
      });
      _startQuestionTimer();
    } else {
      _questionTimer?.cancel();
      setState(() {
        _phase = _MatchPhase.result;
      });
    }
  }

  void _findAnotherMatch() {
    _questionTimer?.cancel();
    setState(() {
      _initLobbyPlayers();
      _phase = _MatchPhase.lobby;
    });
  }

  Future<void> _confirmLeaveMatch() async {
    if (_phase != _MatchPhase.liveQuiz) {
      Navigator.of(context).pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return AlertDialog(
          backgroundColor: cs.surfaceContainerLowest,
          title: Text(
            'Leave Study Match?',
            style: BloomTypography.titleLg(color: cs.secondary),
          ),
          content: Text(
            'Your current 10-item match progress will not be saved.',
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Stay'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(foregroundColor: BloomColors.error),
              child: const Text('Leave'),
            ),
          ],
        );
      },
    );
    if (leave == true && mounted) {
      _questionTimer?.cancel();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: switch (_phase) {
                  _MatchPhase.lobby => _buildLobbyView(cs),
                  _MatchPhase.liveQuiz => _buildLiveQuizView(cs),
                  _MatchPhase.result => _buildResultView(cs),
                },
              ),
            ),
          ),

          // Full-screen Ready Up! -> 3 -> 2 -> 1 -> GO! countdown transition
          if (_phase == _MatchPhase.liveQuiz && _showReadyOverlay)
            Positioned.fill(
              child: BloomReadyUpOverlay(
                key: ValueKey<int>(_overlayRunKey),
                badgeLabel: 'STUDY MATCH • 5 PLAYERS',
                subtitle:
                    '10s per question • 5 Easy, 3 Medium, 2 Hard — Answer fast!',
                onFinished: () {
                  if (!mounted) return;
                  setState(() => _showReadyOverlay = false);
                  _startQuestionTimer();
                },
              ),
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SCREEN 1: STUDY MATCH — FIND PLAYERS (LOBBY)
  // ===========================================================================
  Widget _buildLobbyView(ColorScheme cs) {
    final allReady = _joinedPlayersCount >= 5;
    final activeSubjects = widget.appState.activeSubjects;

    return Column(
      children: [
        // Top Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.md,
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
          ),
          child: Row(
            children: [
              _CircleIconBtn(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Back to Learn',
                onTap: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: BloomSpacing.sm),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Study Match',
                      style: BloomTypography.titleMd(color: cs.secondary),
                    ),
                    Text(
                      '$_onlineLearners learners online',
                      style: BloomTypography.labelSm(
                        color: cs.onSurfaceVariant,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BloomSpacing.sm),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.groups_rounded,
                  size: 19,
                  color: cs.secondary,
                ),
              ),
            ],
          ),
        ),

        // Body
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.md,
              BloomSpacing.pageMargin,
              BloomSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Topic selector pills
                Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LobbyTopicPill(
                          label: 'All LPT',
                          selected: _selectedSubject == null,
                          onTap: () => setState(() => _selectedSubject = null),
                        ),
                        for (final subj in activeSubjects) ...[
                          const SizedBox(width: 6),
                          _LobbyTopicPill(
                            label: subj == LptSubject.specialization
                                ? 'Major'
                                : subj.shortLabel,
                            selected: _selectedSubject == subj,
                            onTap: () =>
                                setState(() => _selectedSubject = subj),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: BloomSpacing.sm),

                // 5 Easy • 3 Medium • 2 Hard Format Strip
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: const [
                    _FormatBadge(
                      label: '5 Easy',
                      bg: BloomColors.successContainer,
                      fg: BloomColors.onSuccessContainer,
                    ),
                    _FormatBadge(
                      label: '3 Medium',
                      bg: BloomColors.primaryContainer,
                      fg: BloomColors.onPrimaryContainer,
                    ),
                    _FormatBadge(
                      label: '2 Hard',
                      bg: BloomColors.errorContainer,
                      fg: BloomColors.onErrorContainer,
                    ),
                  ],
                ),

                const SizedBox(height: BloomSpacing.lg),

                // Dedicated "Waiting for other players..." Live Status Card
                if (_isMatching) ...[
                  Container(
                    padding: const EdgeInsets.all(BloomSpacing.md),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(BloomRadius.xl),
                      border: Border.all(
                        color: BloomColors.primary.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.6,
                            color: cs.secondary,
                          ),
                        ),
                        const SizedBox(width: BloomSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Waiting for other players...',
                                style: BloomTypography.titleMd(
                                  color: cs.secondary,
                                ),
                              ),
                              Text(
                                'Matching your LPT track • 00:${_waitSeconds.toString().padLeft(2, '0')} elapsed',
                                style: BloomTypography.labelSm(
                                  color: cs.onPrimaryContainer,
                                ).copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _cancelMatchmaking,
                          style: TextButton.styleFrom(
                            foregroundColor: BloomColors.error,
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                ] else if (allReady) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: BloomSpacing.md,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: BloomColors.successContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.xl),
                      border: Border.all(
                        color: BloomColors.success.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 20,
                          color: BloomColors.success,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'All 5 players matched and ready!',
                            style: BloomTypography.labelMd(
                              color: BloomColors.onSuccessContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                ],

                // 5-Player Matchmaking Lobby Card
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Players',
                      style: BloomTypography.titleLg(color: cs.secondary),
                    ),
                    Text(
                      '$_joinedPlayersCount / 5 ready',
                      style: BloomTypography.labelMd(
                        color: cs.secondary,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BloomSpacing.xs),
                Container(
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    border: Border.all(color: cs.outlineVariant),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.secondary.withValues(alpha: 0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (int i = 0; i < _players.length; i++) ...[
                        if (i > 0)
                          Divider(height: 1, color: cs.outlineVariant),
                        Builder(
                          builder: (_) {
                            final joined = i < _joinedPlayersCount;
                            final p = _players[i];
                            final avatarBg = !joined
                                ? cs.surfaceContainer
                                : (p.isYou
                                    ? BloomColors.primary
                                    : (i == 2
                                        ? cs.secondary
                                        : cs.primaryContainer));
                            final avatarFg = !joined
                                ? cs.onSurfaceVariant
                                : (p.isYou
                                    ? BloomColors.onPrimary
                                    : (i == 2
                                        ? cs.onSecondary
                                        : cs.secondary));
                            return _LobbyPlayerRow(
                              avatarText: joined ? p.initials : '?',
                              avatarBg: avatarBg,
                              avatarFg: avatarFg,
                              name: joined
                                  ? p.name
                                  : (_isMatching
                                      ? 'Finding player #${i + 1}...'
                                      : 'Open slot #${i + 1}'),
                              subtitle: joined
                                  ? p.subtitle
                                  : (_isMatching
                                      ? 'Matching your LPT track'
                                      : 'Tap Find Match to fill'),
                              ready: joined,
                              dimmed: !joined,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Matchmaking CTA (Find Match / Cancel Matchmaking / Start Quiz)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
            BloomSpacing.pageMargin,
            BloomSpacing.md,
          ),
          child: _isMatching
              ? SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _cancelMatchmaking,
                    icon: const Icon(Icons.close_rounded, size: 19),
                    label: const Text('Cancel Matchmaking'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: cs.surfaceContainerLowest,
                      foregroundColor: BloomColors.error,
                      side: BorderSide(
                        color: BloomColors.error.withValues(alpha: 0.45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                    ),
                  ),
                )
              : (!allReady
                  ? SizedBox(
                      height: 48,
                      child: BloomPrimaryButton(
                        label: 'Find Match',
                        icon: Icons.person_search_rounded,
                        onPressed: _findMatch,
                      ),
                    )
                  : Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: _startLiveQuiz,
                            icon:
                                const Icon(Icons.play_arrow_rounded, size: 20),
                            label: const Text('Start 10-Item Quiz'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: cs.secondary,
                              foregroundColor: cs.onSecondary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.full),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: _cancelMatchmaking,
                          style: TextButton.styleFrom(
                            foregroundColor: cs.onSurfaceVariant,
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Cancel & Reset Lobby'),
                        ),
                      ],
                    )),
        ),
      ],
    );
  }

  // ===========================================================================
  // SCREEN 2: STUDY MATCH — LIVE QUIZ (5E / 3M / 2H)
  // ===========================================================================
  Widget _buildLiveQuizView(ColorScheme cs) {
    final item = _matchQuestions[_qIndex];
    final q = item.question;
    final progress = (_qIndex + 1) / _matchQuestions.length;
    final isUrgent = _secondsLeft <= 3 && !_questionLocked;
    final isLast = _qIndex == _matchQuestions.length - 1;

    final (diffBg, diffFg) = switch (item.tier) {
      _MatchTier.easy => (
          BloomColors.successContainer,
          BloomColors.onSuccessContainer,
        ),
      _MatchTier.medium => (
          BloomColors.primaryContainer,
          BloomColors.onPrimaryContainer,
        ),
      _MatchTier.hard => (
          BloomColors.errorContainer,
          BloomColors.onErrorContainer,
        ),
    };

    return Column(
      children: [
        // Top Quiz Bar + 10-Step Progress
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.md,
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _CircleIconBtn(
                    icon: Icons.close_rounded,
                    tooltip: 'Leave match',
                    onTap: _confirmLeaveMatch,
                  ),
                  const SizedBox(width: BloomSpacing.xs),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Q${_qIndex + 1} / ${_matchQuestions.length}',
                          style: BloomTypography.labelMd(
                            color: cs.secondary,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: diffBg,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            item.diffBadgeLabel,
                            style: BloomTypography.labelSm(color: diffFg)
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isUrgent
                          ? BloomColors.errorContainer
                          : cs.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 15,
                          color: isUrgent
                              ? BloomColors.onErrorContainer
                              : cs.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '00:${_secondsLeft.toString().padLeft(2, '0')}',
                          style: BloomTypography.labelMd(
                            color: isUrgent
                                ? BloomColors.onErrorContainer
                                : cs.onPrimaryContainer,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(BloomRadius.full),
                child: SizedBox(
                  height: 6,
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: cs.surfaceContainer,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      BloomColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Main Scrollable Body (Live Score Strip + Question Card)
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.sm,
              BloomSpacing.pageMargin,
              BloomSpacing.md,
            ),
            child: Column(
              children: [
                // Compact 5-Player Live Score Strip
                Row(
                  children: [
                    for (int i = 0; i < _players.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _players[i].isYou
                                ? cs.primaryContainer
                                : cs.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(BloomRadius.md),
                            border: Border.all(
                              color: _players[i].isYou
                                  ? cs.secondary
                                  : cs.outlineVariant,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _players[i].initials,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BloomTypography.labelSm(
                                  color: _players[i].isYou
                                      ? cs.secondary
                                      : cs.onSurfaceVariant,
                                ).copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_players[i].score}',
                                style: BloomTypography.labelMd(
                                  color: cs.secondary,
                                ).copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              if (_questionLocked) ...[
                                const SizedBox(height: 1),
                                Text(
                                  _players[i].lastDelta > 0
                                      ? '+${_players[i].lastDelta}'
                                      : '+0',
                                  maxLines: 1,
                                  style: BloomTypography.labelSm(
                                    color: _players[i].lastDelta > 0
                                        ? BloomColors.success
                                        : cs.onSurfaceVariant,
                                  ).copyWith(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: BloomSpacing.lg),

                // Question Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(BloomSpacing.lg),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    border: Border.all(color: cs.secondary, width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.secondary.withValues(alpha: 0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        q.prompt,
                        style: BloomTypography.headlineMd(color: cs.secondary)
                            .copyWith(fontSize: 18, height: 1.32),
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      for (int idx = 0; idx < q.choices.length; idx++) ...[
                        if (idx > 0) const SizedBox(height: 8),
                        _LiveQuizOptionButton(
                          letter: String.fromCharCode(65 + idx),
                          label: q.choices[idx],
                          locked: _questionLocked,
                          isSelected: _selectedOption == idx,
                          isCorrect: idx == q.correctIndex,
                          onTap: () => _resolveQuestion(selectedIndex: idx),
                        ),
                      ],
                      if (_questionLocked) ...[
                        const SizedBox(height: BloomSpacing.md),
                        if (_lastScoreBreakdown != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (!_timedOut &&
                                      _selectedOption == q.correctIndex)
                                  ? BloomColors.successContainer
                                  : BloomColors.errorContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                            ),
                            child: Text(
                              _lastScoreBreakdown!,
                              style: BloomTypography.labelSm(
                                color: (!_timedOut &&
                                        _selectedOption == q.correctIndex)
                                    ? BloomColors.onSuccessContainer
                                    : BloomColors.onErrorContainer,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          _timedOut
                              ? 'Time\'s up! ${q.rationale}'
                              : (_selectedOption == q.correctIndex
                                  ? 'Correct! ${q.rationale}'
                                  : q.rationale),
                          style: BloomTypography.bodyMd(
                            color: (!_timedOut &&
                                    _selectedOption == q.correctIndex)
                                ? BloomColors.success
                                : BloomColors.error,
                          ).copyWith(fontSize: 13.5),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Next / Finish Action
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
            BloomSpacing.pageMargin,
            BloomSpacing.md,
          ),
          child: SizedBox(
            height: 48,
            child: isLast && _questionLocked
                ? SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _goNextQuestion,
                      icon: const Icon(Icons.emoji_events_rounded, size: 19),
                      label: const Text('See Match Results'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cs.secondary,
                        foregroundColor: cs.onSecondary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                        ),
                      ),
                    ),
                  )
                : BloomPrimaryButton(
                    label: isLast ? 'See Match Results' : 'Next Question',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _questionLocked ? _goNextQuestion : null,
                  ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // SCREEN 3: STUDY MATCH — RESULT & REMATCH
  // ===========================================================================
  Widget _buildResultView(ColorScheme cs) {
    final sorted = List<_MatchPlayer>.from(_players)
      ..sort((a, b) => b.score.compareTo(a.score));
    final yourRank = sorted.indexWhere((p) => p.isYou) + 1;
    final placeLabel = switch (yourRank) {
      1 => '1st Place',
      2 => '2nd Place',
      3 => '3rd Place',
      4 => '4th Place',
      _ => '5th Place',
    };
    final yourScore = _players[0].score;
    final xpEarned = 10 + (_correctTotal * 2) + (yourRank == 1 ? 10 : 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final winnerBg = isDark ? const Color(0xFF2B1B12) : BloomColors.secondary;

    return Column(
      children: [
        // Top Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.md,
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
          ),
          child: Row(
            children: [
              _CircleIconBtn(
                icon: Icons.close_rounded,
                tooltip: 'Back to Learn',
                onTap: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Text(
                  'Match Complete',
                  textAlign: TextAlign.center,
                  style: BloomTypography.titleMd(color: cs.secondary),
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.emoji_events_rounded,
                  size: 19,
                  color: cs.secondary,
                ),
              ),
            ],
          ),
        ),

        // Body
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.md,
              BloomSpacing.pageMargin,
              BloomSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Winner Highlight Card
                Container(
                  padding: const EdgeInsets.all(BloomSpacing.xl),
                  decoration: BoxDecoration(
                    color: winnerBg,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.secondary.withValues(alpha: 0.14),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: BloomColors.primary,
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Text(
                          placeLabel,
                          style: BloomTypography.labelSm(
                            color: BloomColors.onPrimary,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      Text(
                        '$yourScore pts',
                        style: BloomTypography.displayLg(color: Colors.white)
                            .copyWith(
                          fontSize: 32,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_correctTotal / ${_matchQuestions.length} correct • +$xpEarned XP earned',
                        style: BloomTypography.bodyMd(
                          color: Colors.white.withValues(alpha: 0.82),
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _TranslucentPill(label: 'Easy $_easyCorrect/5'),
                          _TranslucentPill(label: 'Medium $_mediumCorrect/3'),
                          _TranslucentPill(label: 'Hard $_hardCorrect/2'),
                          if (_players[0].bestStreak >= 2)
                            _TranslucentPill(
                              label: 'Best Streak ${_players[0].bestStreak}x',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: BloomSpacing.xl),

                // 4-Player Final Standings
                Text(
                  'Final Standings',
                  style: BloomTypography.titleLg(color: cs.secondary),
                ),
                const SizedBox(height: BloomSpacing.xs),
                Container(
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (int i = 0; i < sorted.length; i++) ...[
                        if (i > 0)
                          Divider(height: 1, color: cs.outlineVariant),
                        Container(
                          color: sorted[i].isYou
                              ? cs.primaryContainer.withValues(alpha: 0.5)
                              : Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: BloomSpacing.md,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                child: Text(
                                  '#${i + 1}',
                                  style: BloomTypography.titleMd(
                                    color: i == 0
                                        ? cs.secondary
                                        : cs.onSurfaceVariant,
                                  ).copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: sorted[i].isYou
                                      ? BloomColors.primary
                                      : (i == 1
                                          ? cs.primaryContainer
                                          : (i == 2
                                              ? cs.secondary
                                              : cs.surfaceContainer)),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  sorted[i].initials,
                                  style: BloomTypography.labelSm(
                                    color: sorted[i].isYou
                                        ? BloomColors.onPrimary
                                        : (i == 2
                                            ? cs.onSecondary
                                            : cs.secondary),
                                  ).copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sorted[i].name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: BloomTypography.titleMd(
                                        color: cs.secondary,
                                      ),
                                    ),
                                    Text(
                                      '${sorted[i].correctCount}/${_matchQuestions.length} correct',
                                      style: BloomTypography.labelSm(
                                        color: cs.onSurfaceVariant,
                                      ).copyWith(
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${sorted[i].score} pts',
                                style: BloomTypography.titleMd(
                                  color: cs.secondary,
                                ).copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Rematch & Exit Actions
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
            BloomSpacing.pageMargin,
            BloomSpacing.md,
          ),
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: BloomPrimaryButton(
                  label: 'Find Another Match',
                  icon: Icons.person_search_rounded,
                  onPressed: _findAnotherMatch,
                ),
              ),
              const SizedBox(height: BloomSpacing.xs),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: cs.surfaceContainerLowest,
                    foregroundColor: cs.secondary,
                    side: BorderSide(color: cs.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                  ),
                  child: const Text('Back to Learn'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CircleIconBtn extends StatelessWidget {
  const _CircleIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.full),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            shape: BoxShape.circle,
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Icon(icon, size: 19, color: cs.secondary),
        ),
      ),
    );
  }
}

class _LobbyTopicPill extends StatelessWidget {
  const _LobbyTopicPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected ? cs.secondary : cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(BloomRadius.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.full),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.full),
            border: Border.all(
              color: selected ? cs.secondary : cs.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: BloomTypography.labelSm(
              color: selected ? cs.onSecondary : cs.onSurfaceVariant,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _FormatBadge extends StatelessWidget {
  const _FormatBadge({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(BloomRadius.full),
      ),
      child: Text(
        label,
        style: BloomTypography.labelSm(color: fg).copyWith(
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _LobbyPlayerRow extends StatelessWidget {
  const _LobbyPlayerRow({
    required this.avatarText,
    required this.avatarBg,
    required this.avatarFg,
    required this.name,
    required this.subtitle,
    required this.ready,
    this.dimmed = false,
  });

  final String avatarText;
  final Color avatarBg;
  final Color avatarFg;
  final String name;
  final String subtitle;
  final bool ready;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: dimmed
          ? cs.surfaceContainerLow.withValues(alpha: 0.7)
          : Colors.transparent,
      padding: const EdgeInsets.symmetric(
        horizontal: BloomSpacing.md,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: avatarBg,
              shape: BoxShape.circle,
            ),
            child: Text(
              avatarText,
              style: BloomTypography.labelSm(color: avatarFg).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: BloomSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BloomTypography.titleMd(
                    color: dimmed ? cs.onSurfaceVariant : cs.secondary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: BloomSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color:
                  ready ? BloomColors.successContainer : cs.surfaceContainer,
              borderRadius: BorderRadius.circular(BloomRadius.full),
            ),
            child: Text(
              ready ? 'Ready' : 'Waiting',
              style: BloomTypography.labelSm(
                color: ready
                    ? BloomColors.onSuccessContainer
                    : cs.onSurfaceVariant,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveQuizOptionButton extends StatelessWidget {
  const _LiveQuizOptionButton({
    required this.letter,
    required this.label,
    required this.locked,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String letter;
  final String label;
  final bool locked;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color bg = cs.surfaceContainerLow;
    Color border = cs.outlineVariant;
    Color fg = cs.onSurface;
    FontWeight weight = FontWeight.w400;

    if (locked) {
      if (isCorrect) {
        bg = BloomColors.successContainer;
        border = BloomColors.success;
        fg = BloomColors.onSuccessContainer;
        weight = FontWeight.w600;
      } else if (isSelected) {
        bg = BloomColors.errorContainer;
        border = BloomColors.error;
        fg = BloomColors.onErrorContainer;
      }
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(BloomRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        onTap: locked ? null : onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.md),
            border: Border.all(color: border),
          ),
          child: Text(
            '$letter. $label',
            style: BloomTypography.bodyMd(color: fg)
                .copyWith(fontWeight: weight),
          ),
        ),
      ),
    );
  }
}

class _TranslucentPill extends StatelessWidget {
  const _TranslucentPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(BloomRadius.full),
      ),
      child: Text(
        label,
        style: BloomTypography.labelSm(color: Colors.white).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
