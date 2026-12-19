import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Reusable full-screen "Ready Up! -> 3 -> 2 -> 1 -> GO!" countdown overlay
/// featuring the Bloom logo at 70% opacity. Used by Match Rush and Study Match.
class BloomReadyUpOverlay extends StatefulWidget {
  const BloomReadyUpOverlay({
    super.key,
    required this.badgeLabel,
    required this.subtitle,
    required this.onFinished,
  });

  final String badgeLabel;
  final String subtitle;
  final VoidCallback onFinished;

  @override
  State<BloomReadyUpOverlay> createState() => _BloomReadyUpOverlayState();
}

class _BloomReadyUpOverlayState extends State<BloomReadyUpOverlay> {
  // Phases: 0 = "Ready Up!", 1 = "3", 2 = "2", 3 = "1", 4 = "GO!", 5 = fading out
  int _phase = 0;
  bool _fadingOut = false;
  Timer? _stepTimer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _scheduleNext(const Duration(milliseconds: 850));
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    super.dispose();
  }

  void _scheduleNext(Duration delay) {
    _stepTimer?.cancel();
    _stepTimer = Timer(delay, () {
      if (!mounted || _completed) return;
      if (_phase < 4) {
        setState(() => _phase += 1);
        final nextDelay = _phase == 4
            ? const Duration(milliseconds: 520)
            : const Duration(milliseconds: 700);
        _scheduleNext(nextDelay);
      } else {
        _finish();
      }
    });
  }

  void _finish() {
    if (_completed) return;
    _completed = true;
    _stepTimer?.cancel();
    setState(() => _fadingOut = true);
    _stepTimer = Timer(const Duration(milliseconds: 260), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayText = switch (_phase) {
      0 => 'Ready Up!',
      1 => '3',
      2 => '2',
      3 => '1',
      _ => 'GO!',
    };
    final isNumber = _phase >= 1 && _phase <= 3;

    return IgnorePointer(
      ignoring: _fadingOut,
      child: AnimatedOpacity(
        opacity: _fadingOut ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        child: Container(
          color: const Color(0xEC261409),
          child: SafeArea(
            child: Stack(
              children: [
                // Subtle warm sunflower radial glow behind the logo
                Center(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          BloomColors.primary.withValues(alpha: 0.22),
                          BloomColors.primary.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),

                // Top-right Skip button for returning speed-runners
                Positioned(
                  top: 12,
                  right: 16,
                  child: TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white.withValues(alpha: 0.72),
                    ),
                    child: const Text('Skip'),
                  ),
                ),

                // Main centered Ready Up + 70% Opacity Bloom Logo + Countdown
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Official Bloom Logo at 70% opacity
                        Opacity(
                          opacity: 0.70,
                          child: Container(
                            width: 108,
                            height: 108,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: BloomColors.primary,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: BloomColors.primary
                                      .withValues(alpha: 0.25),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/app_logo.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: BloomColors.primary,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.local_florist_rounded,
                                    size: 48,
                                    color: BloomColors.secondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Mode pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: BloomColors.primary.withValues(alpha: 0.16),
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                            border: Border.all(
                              color:
                                  BloomColors.primary.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            widget.badgeLabel,
                            style: BloomTypography.labelSm(
                              color: BloomColors.primary,
                            ).copyWith(
                              letterSpacing: 1.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Animated "Ready Up!" -> "3" -> "2" -> "1" -> "GO!"
                        SizedBox(
                          height: 88,
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              transitionBuilder: (child, animation) {
                                final scale = Tween<double>(
                                  begin: 0.65,
                                  end: 1.0,
                                ).animate(
                                  CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOutBack,
                                  ),
                                );
                                return FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: scale,
                                    child: child,
                                  ),
                                );
                              },
                              child: Text(
                                displayText,
                                key: ValueKey<int>(_phase),
                                textAlign: TextAlign.center,
                                style: BloomTypography.displayLg(
                                  color: _phase == 0
                                      ? Colors.white
                                      : BloomColors.primary,
                                ).copyWith(
                                  fontSize: isNumber ? 68 : 42,
                                  height: 1.05,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.subtitle,
                          textAlign: TextAlign.center,
                          style: BloomTypography.bodyMd(
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 60-second timed LET Term-to-Meaning Matching Game matching Stitch
/// "Match Rush Game" with a "Ready Up! -> 3 2 1 GO!" countdown transition.
class MatchRushScreen extends StatefulWidget {
  const MatchRushScreen({super.key});

  @override
  State<MatchRushScreen> createState() => _MatchRushScreenState();
}

enum _MatchTopic { mix, laws, theorists }

class _MatchPair {
  const _MatchPair({
    required this.id,
    required this.left,
    required this.right,
    required this.topic,
  });

  final String id;
  final String left;
  final String right;
  final _MatchTopic topic;
}

class _MatchRushScreenState extends State<MatchRushScreen> {
  static const int _sprintSeconds = 60;

  static const List<_MatchPair> _bank = [
    // Laws
    _MatchPair(
      id: 'law_7836',
      left: 'R.A. 7836',
      right: 'LET Law (1994)',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_4670',
      left: 'R.A. 4670',
      right: 'Magna Carta',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_10533',
      left: 'R.A. 10533',
      right: 'K to 12 Act',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_9155',
      left: 'R.A. 9155',
      right: 'DepEd Governance',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_9293',
      left: 'R.A. 9293',
      right: 'Amended LET Law',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_7610',
      left: 'R.A. 7610',
      right: 'Child Protection',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_10627',
      left: 'R.A. 10627',
      right: 'Anti-Bullying Act',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_7877',
      left: 'R.A. 7877',
      right: 'Anti-Harassment',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_10912',
      left: 'R.A. 10912',
      right: 'CPD Act of 2016',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_7722',
      left: 'R.A. 7722',
      right: 'CHED Creation',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_7796',
      left: 'R.A. 7796',
      right: 'TESDA Act (1994)',
      topic: _MatchTopic.laws,
    ),
    _MatchPair(
      id: 'law_bp232',
      left: 'B.P. 232',
      right: 'Education Act 1982',
      topic: _MatchTopic.laws,
    ),

    // Theorists
    _MatchPair(
      id: 'th_piaget',
      left: 'Piaget',
      right: 'Conservation',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_vygotsky',
      left: 'Vygotsky',
      right: 'Scaffolding (ZPD)',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_erikson',
      left: 'Erikson',
      right: 'Initiative vs. Guilt',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_bandura',
      left: 'Bandura',
      right: 'Social Learning',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_skinner',
      left: 'Skinner',
      right: 'Operant Conditioning',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_pavlov',
      left: 'Pavlov',
      right: 'Classical Conditioning',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_kohlberg',
      left: 'Kohlberg',
      right: 'Moral Development',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_gardner',
      left: 'Gardner',
      right: 'Multiple Intelligences',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_maslow',
      left: 'Maslow',
      right: 'Hierarchy of Needs',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_bruner',
      left: 'Bruner',
      right: 'Spiral Curriculum',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_thorndike',
      left: 'Thorndike',
      right: 'Law of Effect',
      topic: _MatchTopic.theorists,
    ),
    _MatchPair(
      id: 'th_bloom',
      left: 'Bloom',
      right: 'Cognitive Taxonomy',
      topic: _MatchTopic.theorists,
    ),
  ];

  final Random _rng = Random();
  _MatchTopic _topic = _MatchTopic.mix;
  List<_MatchPair> _leftItems = const [];
  List<_MatchPair> _rightItems = const [];
  final Set<String> _matchedIds = <String>{};
  final Set<String> _lastRoundIds = <String>{};
  String? _selectedLeftId;
  String? _wrongRightId;

  String _feedbackText =
      'Tap a term on the left, then match its meaning on the right.';
  _FeedbackTone _feedbackTone = _FeedbackTone.neutral;

  int _secondsLeft = _sprintSeconds;
  int _totalMatchedInSprint = 0;
  int _roundsCleared = 0;
  int _attempts = 0;
  bool _showReadyOverlay = true;
  int _overlayRunKey = 0;
  bool _timeUp = false;

  Timer? _countdownTimer;
  Timer? _wrongFlashTimer;
  Timer? _nextRoundTimer;

  @override
  void initState() {
    super.initState();
    _loadRound(resetFeedback: true);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _wrongFlashTimer?.cancel();
    _nextRoundTimer?.cancel();
    super.dispose();
  }

  void _startSprintTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() {
          _secondsLeft = 0;
          _timeUp = true;
        });
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  void _restartFullSprint({bool showCountdown = true}) {
    _countdownTimer?.cancel();
    _wrongFlashTimer?.cancel();
    _nextRoundTimer?.cancel();
    setState(() {
      _secondsLeft = _sprintSeconds;
      _totalMatchedInSprint = 0;
      _roundsCleared = 0;
      _attempts = 0;
      _timeUp = false;
      _showReadyOverlay = showCountdown;
      _overlayRunKey += 1;
    });
    _loadRound(resetFeedback: true);
    if (!showCountdown) {
      _startSprintTimer();
    }
  }

  void _loadRound({required bool resetFeedback}) {
    final fullPool = _topic == _MatchTopic.mix
        ? List<_MatchPair>.from(_bank)
        : _bank.where((p) => p.topic == _topic).toList();
    // Prefer fresh pairs that were not in the immediately preceding round
    final freshPool =
        fullPool.where((p) => !_lastRoundIds.contains(p.id)).toList();
    final pool = freshPool.length >= 4 ? freshPool : fullPool;
    pool.shuffle(_rng);
    final chosen = pool.take(4).toList(growable: false);
    _lastRoundIds
      ..clear()
      ..addAll(chosen.map((p) => p.id));
    final rightShuffled = List<_MatchPair>.from(chosen)..shuffle(_rng);

    setState(() {
      _leftItems = chosen;
      _rightItems = rightShuffled;
      _matchedIds.clear();
      _selectedLeftId = null;
      _wrongRightId = null;
      if (resetFeedback) {
        _feedbackText =
            'Tap a term on the left, then match its meaning on the right.';
        _feedbackTone = _FeedbackTone.neutral;
      }
    });
  }

  void _selectTopic(_MatchTopic topic) {
    if (_topic == topic) return;
    setState(() => _topic = topic);
    _loadRound(resetFeedback: true);
  }

  void _onTapLeft(_MatchPair pair) {
    if (_timeUp || _showReadyOverlay || _matchedIds.contains(pair.id)) return;
    setState(() {
      _selectedLeftId = pair.id;
      _wrongRightId = null;
    });
  }

  void _onTapRight(_MatchPair pair) {
    if (_timeUp ||
        _showReadyOverlay ||
        _matchedIds.contains(pair.id) ||
        _selectedLeftId == null) {
      return;
    }
    _attempts += 1;
    if (_selectedLeftId == pair.id) {
      _wrongFlashTimer?.cancel();
      setState(() {
        _matchedIds.add(pair.id);
        _totalMatchedInSprint += 1;
        _selectedLeftId = null;
        _wrongRightId = null;
        _feedbackTone = _FeedbackTone.success;
        if (_matchedIds.length == _leftItems.length) {
          _roundsCleared += 1;
          _feedbackText = 'Round cleared! Loading fresh pairs...';
        } else {
          _feedbackText = 'Nice! ${pair.left} = ${pair.right}';
        }
      });

      if (_matchedIds.length == _leftItems.length && !_timeUp) {
        _nextRoundTimer?.cancel();
        _nextRoundTimer = Timer(const Duration(milliseconds: 650), () {
          if (mounted && !_timeUp) {
            _loadRound(resetFeedback: false);
            setState(() {
              _feedbackText = 'Round ${_roundsCleared + 1} — keep going!';
              _feedbackTone = _FeedbackTone.neutral;
            });
          }
        });
      }
    } else {
      _wrongFlashTimer?.cancel();
      setState(() {
        _wrongRightId = pair.id;
        _feedbackTone = _FeedbackTone.error;
        _feedbackText = 'Not quite — try another pair!';
      });
      _wrongFlashTimer = Timer(const Duration(milliseconds: 450), () {
        if (mounted) {
          setState(() => _wrongRightId = null);
        }
      });
    }
  }

  String _formatTimer(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _topicLabel(_MatchTopic topic) {
    switch (topic) {
      case _MatchTopic.mix:
        return 'Mix';
      case _MatchTopic.laws:
        return 'Laws';
      case _MatchTopic.theorists:
        return 'Theorists';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isUrgent = _secondsLeft <= 10 && !_timeUp;
    final accuracy = _attempts == 0
        ? 100
        : ((_totalMatchedInSprint / _attempts) * 100).round().clamp(0, 100);

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  children: [
                    // 1. Minimalist Top Bar + Topic Pills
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
                              InkWell(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.full),
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerLowest,
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: cs.outlineVariant),
                                  ),
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    size: 19,
                                    color: cs.secondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: BloomSpacing.sm),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      'Match Rush',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: BloomTypography.titleMd(
                                        color: cs.secondary,
                                      ),
                                    ),
                                    Text(
                                      '${_matchedIds.length} / ${_leftItems.length} matched • $_totalMatchedInSprint total',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                              const SizedBox(width: BloomSpacing.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isUrgent
                                      ? BloomColors.errorContainer
                                      : cs.primaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.full),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.timer_outlined,
                                      size: 16,
                                      color: isUrgent
                                          ? BloomColors.onErrorContainer
                                          : cs.secondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatTimer(_secondsLeft),
                                      style: BloomTypography.labelMd(
                                        color: isUrgent
                                            ? BloomColors.onErrorContainer
                                            : cs.onPrimaryContainer,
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
                          ),
                          const SizedBox(height: BloomSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final t in _MatchTopic.values) ...[
                                if (t != _MatchTopic.mix)
                                  const SizedBox(width: 6),
                                _RushTopicPill(
                                  label: _topicLabel(t),
                                  selected: _topic == t,
                                  onTap: () => _selectTopic(t),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    // 2. Main Game Board or Time's Up Summary
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          BloomSpacing.pageMargin,
                          BloomSpacing.md,
                          BloomSpacing.pageMargin,
                          BloomSpacing.md,
                        ),
                        child: _timeUp
                            ? _buildTimeUpCard(cs, accuracy)
                            : Column(
                                children: [
                                  // Feedback Banner
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: BloomSpacing.md,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerLowest,
                                      borderRadius:
                                          BorderRadius.circular(BloomRadius.xl),
                                      border: Border.all(
                                        color: cs.outlineVariant,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _feedbackText,
                                            style: BloomTypography.bodyMd(
                                              color: switch (_feedbackTone) {
                                                _FeedbackTone.success =>
                                                  BloomColors.success,
                                                _FeedbackTone.error =>
                                                  BloomColors.error,
                                                _FeedbackTone.neutral =>
                                                  cs.onSurfaceVariant,
                                              },
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          switch (_feedbackTone) {
                                            _FeedbackTone.success =>
                                              Icons.check_circle_outline_rounded,
                                            _FeedbackTone.error =>
                                              Icons.error_outline_rounded,
                                            _FeedbackTone.neutral =>
                                              Icons.touch_app_outlined,
                                          },
                                          size: 20,
                                          color: switch (_feedbackTone) {
                                            _FeedbackTone.success =>
                                              BloomColors.success,
                                            _FeedbackTone.error =>
                                              BloomColors.error,
                                            _FeedbackTone.neutral =>
                                              cs.secondary,
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: BloomSpacing.lg),

                                  // 2-Column Matching Grid
                                  for (int i = 0; i < _leftItems.length; i++) ...[
                                    if (i > 0)
                                      const SizedBox(height: BloomSpacing.sm),
                                    IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: _MatchTile(
                                              label: _leftItems[i].left,
                                              isTerm: true,
                                              state: _matchedIds
                                                      .contains(_leftItems[i].id)
                                                  ? _TileState.matched
                                                  : (_selectedLeftId ==
                                                          _leftItems[i].id
                                                      ? _TileState.selected
                                                      : _TileState.idle),
                                              onTap: () =>
                                                  _onTapLeft(_leftItems[i]),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: BloomSpacing.sm,
                                          ),
                                          Expanded(
                                            child: _MatchTile(
                                              label: _rightItems[i].right,
                                              isTerm: false,
                                              state: _matchedIds.contains(
                                                _rightItems[i].id,
                                              )
                                                  ? _TileState.matched
                                                  : (_wrongRightId ==
                                                          _rightItems[i].id
                                                      ? _TileState.wrong
                                                      : _TileState.idle),
                                              onTap: () =>
                                                  _onTapRight(_rightItems[i]),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                      ),
                    ),

                    // 3. Bottom Action
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        BloomSpacing.pageMargin,
                        BloomSpacing.xs,
                        BloomSpacing.pageMargin,
                        BloomSpacing.md,
                      ),
                      child: SizedBox(
                        height: 48,
                        child: BloomPrimaryButton(
                          label: _timeUp ? 'Play Again (60s)' : 'New Round',
                          icon: Icons.refresh_rounded,
                          onPressed: () {
                            if (_timeUp) {
                              _restartFullSprint(showCountdown: true);
                            } else {
                              _loadRound(resetFeedback: true);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Full-screen Ready Up! -> 3 -> 2 -> 1 -> GO! transition overlay
          if (_showReadyOverlay)
            Positioned.fill(
              child: BloomReadyUpOverlay(
                key: ValueKey<int>(_overlayRunKey),
                badgeLabel: 'MATCH RUSH • 60S SPRINT',
                subtitle: 'Tap a term on the left, then match its meaning!',
                onFinished: () {
                  if (!mounted) return;
                  setState(() => _showReadyOverlay = false);
                  _startSprintTimer();
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeUpCard(ColorScheme cs, int accuracy) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(BloomSpacing.xl),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BloomRadius.xl),
        border: Border.all(color: cs.secondary, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: BloomColors.secondary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.emoji_events_rounded,
              size: 30,
              color: cs.secondary,
            ),
          ),
          const SizedBox(height: BloomSpacing.md),
          Text(
            'Time\'s Up!',
            style: BloomTypography.headlineLg(color: cs.secondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Great speed recall — keep chaining rounds to sharpen your LET instincts.',
            textAlign: TextAlign.center,
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: BloomSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _RushStatBox(
                  value: '$_totalMatchedInSprint',
                  label: 'Matched',
                ),
              ),
              const SizedBox(width: BloomSpacing.xs),
              Expanded(
                child: _RushStatBox(
                  value: '$_roundsCleared',
                  label: 'Rounds',
                ),
              ),
              const SizedBox(width: BloomSpacing.xs),
              Expanded(
                child: _RushStatBox(
                  value: '$accuracy%',
                  label: 'Accuracy',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _FeedbackTone { neutral, success, error }

enum _TileState { idle, selected, matched, wrong }

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.label,
    required this.isTerm,
    required this.state,
    required this.onTap,
  });

  final String label;
  final bool isTerm;
  final _TileState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color bg = cs.surfaceContainerLowest;
    Color border = cs.outlineVariant;
    Color fg = isTerm ? cs.secondary : cs.onSurface;

    switch (state) {
      case _TileState.selected:
        bg = cs.primaryContainer;
        border = cs.secondary;
        fg = cs.secondary;
        break;
      case _TileState.matched:
        bg = BloomColors.successContainer;
        border = BloomColors.success;
        fg = BloomColors.onSuccessContainer;
        break;
      case _TileState.wrong:
        bg = BloomColors.errorContainer;
        border = BloomColors.error;
        fg = BloomColors.onErrorContainer;
        break;
      case _TileState.idle:
        break;
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(BloomRadius.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.xl),
        onTap: state == _TileState.matched ? null : onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 74),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.xl),
            border: Border.all(color: border, width: 1.8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: isTerm
                ? BloomTypography.titleMd(color: fg)
                : BloomTypography.bodyMd(color: fg),
          ),
        ),
      ),
    );
  }
}

class _RushTopicPill extends StatelessWidget {
  const _RushTopicPill({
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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

class _RushStatBox extends StatelessWidget {
  const _RushStatBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(BloomRadius.md),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: BloomTypography.headlineMd(color: cs.secondary).copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
