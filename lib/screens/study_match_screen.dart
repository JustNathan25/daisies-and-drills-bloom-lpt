import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bloom_models.dart';
import '../services/study_match_realtime_service.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'match_rush_screen.dart';

/// Complete 4-stage Study Match flow faithfully matching Google Stitch:
/// 1. Study Match — Main Lobby (Your Study Record, Select Game Mode, Find a Match / Play with Bots)
/// 2. Study Match — Find Players / Waiting Room (10-Item Quiz 5E/3M/2H, 5-player slots, Waiting + Cancel, Ready -> Start)
/// 3. Ready Up! (70% Bloom logo -> 3 -> 2 -> 1 -> GO!) -> Live Quiz (10s/question, 5 players, fair scoring)
/// 4. Study Match — Result & Rematch (podium, breakdown, Final Standings, updates Your Study Record)
class StudyMatchScreen extends StatefulWidget {
  const StudyMatchScreen({super.key, required this.appState});

  final BloomAppState appState;

  @override
  State<StudyMatchScreen> createState() => _StudyMatchScreenState();
}

enum _MatchPhase { mainLobby, waitingRoom, liveQuiz, result }

enum _MatchTier { easy, medium, hard }

class _MatchPlayer {
  _MatchPlayer({
    required this.id,
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.isYou,
    required this.skillRate,
    this.isBot = false,
    this.isReady = true,
  });

  final String id;
  final String initials;
  final String name;
  final String subtitle;
  final bool isYou;
  final double skillRate;
  final bool isBot;
  bool isReady;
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
  static const int _revealSeconds = 3;
  static const String _prefWinsKey = 'bloom_study_match_wins_v1';
  static const String _prefPlayedKey = 'bloom_study_match_played_v1';
  static const String _prefCorrectKey = 'bloom_study_match_correct_v1';
  static const String _prefAnsweredKey = 'bloom_study_match_answered_v1';
  static const String _prefWinStreakKey = 'bloom_study_match_streak_v1';
  static const String _prefBestScoreKey = 'bloom_study_match_best_score_v1';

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
  _MatchPhase _phase = _MatchPhase.mainLobby;

  // Persisted Study Record stats
  int _matchesWon = 0;
  int _matchesPlayed = 0;
  int _totalCorrectEver = 0;
  int _totalAnsweredEver = 0;
  int _winStreak = 0;
  int _bestScore = 0;

  // Waiting room & Realtime room state
  static const int _autoBackfillSeconds = 12;
  bool _isSearching = false;
  bool _isBotMatch = false;
  bool _youReadyConfirmed = false;
  bool _isReadyingUp = false;
  bool _backfillLocked = false;
  bool _isRealtimeRoom = false;
  String? _activeRoomId;
  String? _roomHostUserId;
  List<String> _sharedQuestionIds = const [];
  RealtimeChannel? _roomChannel;
  int _joinedPlayersCount = 1; // 1 (You) -> fills up to 5
  int _waitSeconds = 0;
  int _onlineLearners = 21;
  late List<_MatchPlayer> _players;
  RealtimeChannel? _presenceChannel;
  Timer? _matchTimer;
  Timer? _waitClockTimer;
  Timer? _readyTimer;

  // Live quiz state
  bool _showReadyOverlay = false;
  int _overlayRunKey = 0;
  List<_MatchQuestionItem> _matchQuestions = const [];
  int _qIndex = 0;
  int _secondsLeft = _secondsPerQuestion;
  int _revealSecondsLeft = _revealSeconds;
  int? _selectedOption;
  int _selectedAtSecondsLeft = 0;
  bool _questionLocked = false;
  Timer? _questionTimer;
  Timer? _revealTimer;

  // Current match breakdown stats
  int _correctTotal = 0;
  int _easyCorrect = 0;
  int _mediumCorrect = 0;
  int _hardCorrect = 0;
  String? _lastScoreBreakdown;

  @override
  void initState() {
    super.initState();
    _initLobbyPlayers();
    _loadStudyRecord();
    _subscribePresenceSafe();
  }

  @override
  void dispose() {
    _matchTimer?.cancel();
    _waitClockTimer?.cancel();
    _readyTimer?.cancel();
    _questionTimer?.cancel();
    _revealTimer?.cancel();
    _detachRoomChannel(leaveInDb: _phase == _MatchPhase.waitingRoom);
    _unsubscribePresenceSafe();
    super.dispose();
  }

  Future<void> _loadStudyRecord() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _matchesWon = prefs.getInt(_prefWinsKey) ?? 0;
        _matchesPlayed = prefs.getInt(_prefPlayedKey) ?? 0;
        _totalCorrectEver = prefs.getInt(_prefCorrectKey) ?? 0;
        _totalAnsweredEver = prefs.getInt(_prefAnsweredKey) ?? 0;
        _winStreak = prefs.getInt(_prefWinStreakKey) ?? 0;
        _bestScore = prefs.getInt(_prefBestScoreKey) ?? 0;
      });
    } catch (_) {}
  }

  Future<void> _recordMatchResult({
    required bool won,
    required int score,
    required int correct,
    required int total,
  }) async {
    final nextWins = won ? _matchesWon + 1 : _matchesWon;
    final nextPlayed = _matchesPlayed + 1;
    final nextCorrect = _totalCorrectEver + correct;
    final nextAnswered = _totalAnsweredEver + total;
    final nextStreak = won ? _winStreak + 1 : 0;
    final nextBest = max(_bestScore, score);

    setState(() {
      _matchesWon = nextWins;
      _matchesPlayed = nextPlayed;
      _totalCorrectEver = nextCorrect;
      _totalAnsweredEver = nextAnswered;
      _winStreak = nextStreak;
      _bestScore = nextBest;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefWinsKey, nextWins);
      await prefs.setInt(_prefPlayedKey, nextPlayed);
      await prefs.setInt(_prefCorrectKey, nextCorrect);
      await prefs.setInt(_prefAnsweredKey, nextAnswered);
      await prefs.setInt(_prefWinStreakKey, nextStreak);
      await prefs.setInt(_prefBestScoreKey, nextBest);
    } catch (_) {}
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
              setState(() {
                _onlineLearners = max(18, 17 + states.length);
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
    } catch (_) {}
  }

  void _unsubscribePresenceSafe() {
    final ch = _presenceChannel;
    if (ch == null) return;
    _presenceChannel = null;
    try {
      Supabase.instance.client.removeChannel(ch);
    } catch (_) {}
  }

  bool get _isRoomHost {
    if (!_isRealtimeRoom) return true;
    final uid = StudyMatchRealtimeService.currentUserId;
    return uid != null && uid == _roomHostUserId;
  }

  String _initialsFromName(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'LP';
    if (parts.length == 1) {
      return parts.first.substring(0, min(2, parts.first.length)).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _detachRoomChannel({required bool leaveInDb}) {
    final roomId = _activeRoomId;
    final wasHost = _isRoomHost;
    final wasWaiting = _phase == _MatchPhase.waitingRoom;
    StudyMatchRealtimeService.removeChannel(_roomChannel);
    _roomChannel = null;
    _activeRoomId = null;
    _roomHostUserId = null;
    _isRealtimeRoom = false;
    _sharedQuestionIds = const [];
    if (leaveInDb && roomId != null) {
      StudyMatchRealtimeService.leaveRoom(
        roomId: roomId,
        isHost: wasHost,
        wasWaiting: wasWaiting,
      );
    }
  }

  void _initLobbyPlayers() {
    final peers = List.of(_peerRoster)..shuffle(_rng);
    final trackTag = widget.appState.trackSummary.split('•').first.trim();
    _players = [
      _MatchPlayer(
        id: StudyMatchRealtimeService.currentUserId ?? 'you',
        initials: 'YOU',
        name: 'You',
        subtitle: 'Host • $trackTag',
        isYou: true,
        skillRate: 1.0,
        isBot: false,
        isReady: true,
      ),
      for (int i = 0; i < 4; i++)
        _MatchPlayer(
          id: 'bot_${i + 1}',
          initials: peers[i].initials,
          name: '${peers[i].name.split(' ').first} (Bot)',
          subtitle: 'AI Practice Bot • ${peers[i].sub.split('•').first.trim()}',
          isYou: false,
          skillRate: peers[i].skill,
          isBot: true,
          isReady: true,
        ),
    ];
    _isSearching = false;
    _isBotMatch = false;
    _youReadyConfirmed = false;
    _isReadyingUp = false;
    _backfillLocked = false;
    _joinedPlayersCount = 1;
    _waitSeconds = 0;
  }

  void _syncPlayersFromRealtime(List<StudyMatchPlayerRecord> rows) {
    final uid = StudyMatchRealtimeService.currentUserId;
    final realPlayers = <_MatchPlayer>[];
    for (final r in rows) {
      final isYou = r.userId == uid;
      final isHost = r.userId == _roomHostUserId;
      realPlayers.add(
        _MatchPlayer(
          id: r.userId,
          initials: isYou ? 'YOU' : r.initials,
          name: isYou ? 'You' : r.displayName,
          subtitle: isHost ? 'Host • ${r.trackLabel}' : r.trackLabel,
          isYou: isYou,
          skillRate: 0.75,
          isBot: false,
          isReady: r.isReady,
        )
          ..score = r.score
          ..correctCount = r.correctCount
          ..streak = r.streak,
      );
    }
    // Keep YOU first so index 0 is always the local player
    realPlayers.sort((a, b) {
      if (a.isYou) return -1;
      if (b.isYou) return 1;
      return 0;
    });
    if (realPlayers.isEmpty) return;

    // Pad remaining slots with bots (hidden until filled or auto-backfilled)
    final peers = List.of(_peerRoster);
    final padded = List<_MatchPlayer>.from(realPlayers);
    int botIdx = 0;
    while (padded.length < 5 && botIdx < peers.length) {
      final p = peers[botIdx++];
      padded.add(
        _MatchPlayer(
          id: 'bot_fill_$botIdx',
          initials: p.initials,
          name: '${p.name.split(' ').first} (Bot)',
          subtitle: 'AI Practice Bot • ${p.sub.split('•').first.trim()}',
          isYou: false,
          skillRate: p.skill,
          isBot: true,
          isReady: true,
        ),
      );
    }

    if (!mounted) return;
    setState(() {
      _players = padded;
      if (!_backfillLocked) {
        _joinedPlayersCount = realPlayers.length.clamp(1, 5);
        if (_joinedPlayersCount >= 5) {
          _isSearching = false;
          _waitClockTimer?.cancel();
        }
      }
      final me = realPlayers.where((p) => p.isYou).firstOrNull;
      if (me != null) {
        _youReadyConfirmed = me.isReady;
      }
    });
  }

  /// Enters Waiting Room from Main Lobby, joins/creates a real Supabase room
  /// when online & signed in, and listens for real peers in real time.
  Future<void> _enterWaitingRoomAndFind() async {
    _matchTimer?.cancel();
    _waitClockTimer?.cancel();
    _readyTimer?.cancel();
    _detachRoomChannel(leaveInDb: true);
    _initLobbyPlayers();

    setState(() {
      _phase = _MatchPhase.waitingRoom;
      _isSearching = true;
      _joinedPlayersCount = 1;
      _waitSeconds = 0;
    });

    _waitClockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || !_isSearching) {
        t.cancel();
        return;
      }
      setState(() => _waitSeconds += 1);
      // Auto-backfill remaining empty seats with bots after 12s so no tester stalls
      if (_waitSeconds >= _autoBackfillSeconds && _joinedPlayersCount < 5) {
        t.cancel();
        setState(() {
          _backfillLocked = true;
          _joinedPlayersCount = 5;
          _isSearching = false;
        });
      }
    });

    final proposed = _buildTenItemMatch();
    final proposedIds =
        proposed.map((e) => e.question.id).toList(growable: false);
    final trackTag = widget.appState.trackSummary.split('•').first.trim();
    final room = (widget.appState.isSignedIn && !widget.appState.isPreviewMode)
        ? await StudyMatchRealtimeService.joinOrCreateRoom(
            displayName: widget.appState.learnerName,
            initials: _initialsFromName(widget.appState.learnerName),
            trackLabel: trackTag,
            proposedQuestionIds: proposedIds,
          )
        : null;

    if (!mounted || _phase != _MatchPhase.waitingRoom) {
      // User cancelled or exited mid-flight — clean up the orphan room immediately
      if (room != null) {
        StudyMatchRealtimeService.leaveRoom(
          roomId: room.id,
          isHost: room.hostUserId == StudyMatchRealtimeService.currentUserId,
          wasWaiting: true,
        );
      }
      return;
    }

    if (room != null) {
      _isRealtimeRoom = true;
      _activeRoomId = room.id;
      _roomHostUserId = room.hostUserId;
      _sharedQuestionIds = room.questionIds;

      final initialPlayers =
          await StudyMatchRealtimeService.fetchPlayers(room.id);
      if (!mounted || _phase != _MatchPhase.waitingRoom) return;
      _syncPlayersFromRealtime(initialPlayers);

      _roomChannel = StudyMatchRealtimeService.subscribeToRoom(
        roomId: room.id,
        onPlayersDirty: () async {
          if (!mounted || _activeRoomId != room.id) return;
          final latest = await StudyMatchRealtimeService.fetchPlayers(room.id);
          if (!mounted || _activeRoomId != room.id) return;
          if (_phase == _MatchPhase.waitingRoom) {
            _syncPlayersFromRealtime(latest);
          }
        },
        onRoomUpdated: (updated) {
          if (!mounted || _activeRoomId != updated.id) return;
          if (updated.status == 'in_progress' &&
              _phase == _MatchPhase.waitingRoom) {
            _sharedQuestionIds = updated.questionIds;
            _joinedPlayersCount = 5;
            _isSearching = false;
            _waitClockTimer?.cancel();
            _startLiveQuiz();
          } else if (updated.status == 'cancelled' &&
              _phase == _MatchPhase.waitingRoom) {
            _cancelToMainLobby();
          }
        },
        onMatchStartBroadcast: (broadcastIds) {
          if (!mounted || _phase != _MatchPhase.waitingRoom) return;
          if (broadcastIds.length >= 10) {
            _sharedQuestionIds = broadcastIds;
          }
          _backfillLocked = true;
          _joinedPlayersCount = 5;
          _isSearching = false;
          _waitClockTimer?.cancel();
          _startLiveQuiz();
        },
        onScoreBroadcast: (packet) {
          if (!mounted ||
              (_phase != _MatchPhase.liveQuiz &&
                  _phase != _MatchPhase.result)) {
            return;
          }
          final idx = _players.indexWhere((p) => p.id == packet.userId);
          if (idx <= 0) return;
          setState(() {
            _players[idx].score = packet.score;
            _players[idx].lastDelta = packet.delta;
            _players[idx].correctCount = packet.correctCount;
            _players[idx].streak = packet.streak;
          });
        },
      );
    } else {
      // Offline / Preview fallback: smoothly fill with AI bots
      _matchTimer = Timer.periodic(const Duration(milliseconds: 550), (t) {
        if (!mounted || !_isSearching) {
          t.cancel();
          return;
        }
        if (_joinedPlayersCount < 5) {
          setState(() => _joinedPlayersCount += 1);
        }
        if (_joinedPlayersCount >= 5) {
          t.cancel();
          _waitClockTimer?.cancel();
          setState(() => _isSearching = false);
        }
      });
    }
  }

  void _cancelToMainLobby() {
    _matchTimer?.cancel();
    _waitClockTimer?.cancel();
    _readyTimer?.cancel();
    _detachRoomChannel(leaveInDb: true);
    setState(() {
      _initLobbyPlayers();
      _phase = _MatchPhase.mainLobby;
    });
  }

  Future<void> _confirmReadyInRoom() async {
    if (_isReadyingUp || _youReadyConfirmed) return;
    setState(() => _isReadyingUp = true);
    if (_activeRoomId != null) {
      await StudyMatchRealtimeService.setReady(_activeRoomId!, true);
    }
    _readyTimer?.cancel();
    _readyTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _isReadyingUp = false;
        _youReadyConfirmed = true;
      });
    });
  }

  Future<void> _hostLaunchLiveQuiz() async {
    _waitClockTimer?.cancel();
    setState(() {
      _joinedPlayersCount = 5;
      _isSearching = false;
    });
    if (_isRealtimeRoom && _activeRoomId != null && _isRoomHost) {
      await StudyMatchRealtimeService.hostStartMatch(
        roomId: _activeRoomId!,
        channel: _roomChannel,
        questionIds: _sharedQuestionIds,
      );
    }
    if (mounted && _phase == _MatchPhase.waitingRoom) {
      _startLiveQuiz();
    }
  }

  void _startSoloWithBots() {
    _matchTimer?.cancel();
    _waitClockTimer?.cancel();
    _readyTimer?.cancel();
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
      for (int i = 0; i < 4; i++)
        _MatchPlayer(
          id: 'bot_${i + 1}',
          initials: peers[i].initials,
          name: '${peers[i].name.split(' ').first} (Bot)',
          subtitle: 'AI Practice Bot • ${peers[i].sub.split('•').first.trim()}',
          isYou: false,
          skillRate: peers[i].skill,
          isBot: true,
          isReady: true,
        ),
    ];
    _isSearching = false;
    _isBotMatch = true;
    _youReadyConfirmed = true;
    _joinedPlayersCount = 5;
    _waitSeconds = 0;
    _startLiveQuiz();
  }

  List<_MatchQuestionItem> _buildTenItemMatch() {
    // If inside a shared Realtime room, resolve the room's exact 10 question IDs
    if (_sharedQuestionIds.length >= 10) {
      final sharedQs = widget.appState.questionsByIdsAnyPool(_sharedQuestionIds);
      if (sharedQs.length >= 10) {
        final top10 = sharedQs.take(10).toList(growable: false);
        return <_MatchQuestionItem>[
          for (int i = 0; i < 5; i++)
            _MatchQuestionItem(
              question: top10[i],
              tier: _MatchTier.easy,
              tierIndex: i + 1,
              tierTotal: 5,
            ),
          for (int i = 0; i < 3; i++)
            _MatchQuestionItem(
              question: top10[5 + i],
              tier: _MatchTier.medium,
              tierIndex: i + 1,
              tierTotal: 3,
            ),
          for (int i = 0; i < 2; i++)
            _MatchQuestionItem(
              question: top10[8 + i],
              tier: _MatchTier.hard,
              tierIndex: i + 1,
              tierTotal: 2,
            ),
        ];
      }
    }

    final fallbackPool = widget.appState.allQuestions;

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

    return <_MatchQuestionItem>[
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
    _revealTimer?.cancel();
    setState(() {
      _matchQuestions = questions;
      _qIndex = 0;
      _secondsLeft = _secondsPerQuestion;
      _revealSecondsLeft = _revealSeconds;
      _selectedOption = null;
      _selectedAtSecondsLeft = 0;
      _questionLocked = false;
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
    _revealTimer?.cancel();
    setState(() {
      _secondsLeft = _secondsPerQuestion;
      _revealSecondsLeft = _revealSeconds;
    });
    _questionTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _questionLocked) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
        _revealCurrentQuestion();
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  /// Player can freely pick or change their answer during the 10-second window.
  void _selectOptionDuringCountdown(int index) {
    if (_questionLocked || _secondsLeft <= 0) return;
    setState(() {
      _selectedOption = index;
      _selectedAtSecondsLeft = _secondsLeft;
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

  /// Locks all 5 players at 00:00, scores everyone simultaneously, and runs
  /// a 3-second synchronized Answer Reveal before auto-advancing.
  void _revealCurrentQuestion() {
    if (_questionLocked) return;
    _questionTimer?.cancel();

    final item = _matchQuestions[_qIndex];
    final basePts = _basePointsFor(item.tier);
    final isRight =
        _selectedOption != null && _selectedOption == item.question.correctIndex;

    final you = _players[0];
    String breakdown;
    if (isRight) {
      you.streak += 1;
      if (you.streak > you.bestStreak) you.bestStreak = you.streak;
      you.correctCount += 1;
      final speedPts = _selectedAtSecondsLeft.clamp(0, _secondsPerQuestion) * 10;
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
      breakdown = _selectedOption == null ? '+0 pts (No answer)' : '+0 pts';
    }

    // Broadcast YOUR score in real time to all other human players in the room
    if (_isRealtimeRoom && _activeRoomId != null) {
      StudyMatchRealtimeService.publishScore(
        roomId: _activeRoomId!,
        channel: _roomChannel,
        score: you.score,
        delta: you.lastDelta,
        correctCount: you.correctCount,
        streak: you.streak,
        questionIndex: _qIndex,
      );
    }

    // Only simulate scores for AI bot seats; real humans score via Broadcast!
    final tierPenalty = switch (item.tier) {
      _MatchTier.easy => 0.0,
      _MatchTier.medium => 0.12,
      _MatchTier.hard => 0.28,
    };
    for (int i = 1; i < _players.length; i++) {
      final p = _players[i];
      if (!p.isBot) continue;
      final chance = (p.skillRate - tierPenalty).clamp(0.25, 0.90);
      if (_rng.nextDouble() <= chance) {
        p.streak += 1;
        if (p.streak > p.bestStreak) p.bestStreak = p.streak;
        p.correctCount += 1;
        final peerSecsLeft = 2 + _rng.nextInt(8);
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
      _questionLocked = true;
      _revealSecondsLeft = _revealSeconds;
      _lastScoreBreakdown = breakdown;
    });

    // 3-second synchronized reveal countdown -> auto-advance
    _revealTimer?.cancel();
    _revealTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _phase != _MatchPhase.liveQuiz) {
        t.cancel();
        return;
      }
      if (_revealSecondsLeft <= 1) {
        t.cancel();
        _goNextQuestion();
      } else {
        setState(() => _revealSecondsLeft -= 1);
      }
    });
  }

  void _goNextQuestion() {
    _revealTimer?.cancel();
    if (_qIndex + 1 < _matchQuestions.length) {
      for (final p in _players) {
        p.lastDelta = 0;
      }
      setState(() {
        _qIndex += 1;
        _selectedOption = null;
        _selectedAtSecondsLeft = 0;
        _questionLocked = false;
        _lastScoreBreakdown = null;
      });
      _startQuestionTimer();
    } else {
      _questionTimer?.cancel();
      final sorted = List<_MatchPlayer>.from(_players)
        ..sort((a, b) => b.score.compareTo(a.score));
      final won = sorted.isNotEmpty && sorted.first.isYou;
      _recordMatchResult(
        won: won,
        score: _players[0].score,
        correct: _correctTotal,
        total: _matchQuestions.length,
      );
      if (_isRealtimeRoom && _activeRoomId != null && _isRoomHost) {
        StudyMatchRealtimeService.finishRoom(_activeRoomId!);
      }
      _detachRoomChannel(leaveInDb: false);
      setState(() {
        _phase = _MatchPhase.result;
      });
    }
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
      _revealTimer?.cancel();
      _detachRoomChannel(leaveInDb: true);
      setState(() {
        _initLobbyPlayers();
        _phase = _MatchPhase.mainLobby;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return PopScope(
      canPop: _phase != _MatchPhase.liveQuiz,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _phase == _MatchPhase.liveQuiz) {
          _confirmLeaveMatch();
        }
      },
      child: Scaffold(
        backgroundColor: cs.surface,
        body: Stack(
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: switch (_phase) {
                    _MatchPhase.mainLobby => _buildMainLobbyView(cs),
                    _MatchPhase.waitingRoom => _buildWaitingRoomView(cs),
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
                  badgeLabel: _isBotMatch
                      ? 'STUDY MATCH • VS BOTS (5 PLAYERS)'
                      : 'STUDY MATCH • 5 PLAYERS',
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
      ),
    );
  }

  // ===========================================================================
  // STAGE 1: STUDY MATCH — MAIN LOBBY (Stitch #36)
  // ===========================================================================
  Widget _buildMainLobbyView(ColorScheme cs) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recordBg = isDark ? const Color(0xFF2B1B12) : BloomColors.secondary;
    final trackTag = widget.appState.trackSummary.split('•').first.trim();
    final accuracyPct = _totalAnsweredEver == 0
        ? 0
        : ((_totalCorrectEver / _totalAnsweredEver) * 100).round();
    final rankPill = _matchesPlayed == 0
        ? 'New Player'
        : (accuracyPct >= 85
            ? 'Top 10%'
            : (accuracyPct >= 70 ? 'Top 25%' : 'Rising'));

    return Column(
      children: [
        // Minimalist Top Bar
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

        // Main Content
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
                // Dark Espresso "Your Study Record" Card
                Container(
                  padding: const EdgeInsets.all(BloomSpacing.md),
                  decoration: BoxDecoration(
                    color: recordBg,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.secondary.withValues(alpha: 0.12),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: BloomColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              'YOU',
                              style: BloomTypography.labelMd(
                                color: BloomColors.onPrimary,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Study Record',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: BloomTypography.titleLg(
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '$trackTag • Season 1',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: BloomTypography.labelSm(
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: BloomColors.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                            ),
                            child: Text(
                              rankPill,
                              style: BloomTypography.labelSm(
                                color: BloomColors.onPrimaryContainer,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: _RecordMetricTile(
                              label: 'Matches Won',
                              value: '$_matchesWon',
                              highlightValue: true,
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: _RecordMetricTile(
                              label: 'Accuracy',
                              value: '$accuracyPct%',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: _RecordMetricTile(
                              label: 'Win Streak',
                              value: '$_winStreak',
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: _RecordMetricTile(
                              label: 'Best Score',
                              value: '$_bestScore',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: BloomSpacing.xl),

                // Select Game Mode Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Game Mode',
                      style: BloomTypography.titleLg(color: cs.secondary),
                    ),
                    Text(
                      'Up to 5 players',
                      style: BloomTypography.labelSm(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BloomSpacing.sm),

                // Available Mode: 10-Item Quiz
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    border: Border.all(color: cs.secondary, width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.secondary.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                        ),
                        child: Icon(
                          Icons.quiz_outlined,
                          size: 21,
                          color: cs.secondary,
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '10-Item Quiz',
                              style: BloomTypography.titleMd(
                                color: cs.secondary,
                              ),
                            ),
                            Text(
                              '5 Easy • 3 Medium • 2 Hard • 10s/item',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BloomTypography.labelSm(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: BloomColors.successContainer,
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Text(
                          'Available',
                          style: BloomTypography.labelSm(
                            color: BloomColors.onSuccessContainer,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BloomSpacing.xs),

                // Coming Soon: Speed Duel
                const _ComingSoonModeCard(
                  icon: Icons.bolt_rounded,
                  title: 'Speed Duel',
                  subtitle: '60s rapid-fire LPT race',
                ),
                const SizedBox(height: BloomSpacing.xs),

                // Coming Soon: Team Relay
                const _ComingSoonModeCard(
                  icon: Icons.groups_3_outlined,
                  title: 'Team Relay',
                  subtitle: '2v2 collaborative review',
                ),
              ],
            ),
          ),
        ),

        // Bottom CTAs: Find a Match + Play with Bots (Solo)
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
                  label: 'Find a Match',
                  icon: Icons.person_search_rounded,
                  onPressed: _enterWaitingRoomAndFind,
                ),
              ),
              const SizedBox(height: BloomSpacing.xs),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _startSoloWithBots,
                  icon: const Icon(Icons.smart_toy_outlined, size: 19),
                  label: const Text('Play with Bots (Solo)'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: cs.surfaceContainerLowest,
                    foregroundColor: cs.secondary,
                    side: BorderSide(color: cs.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // STAGE 2: STUDY MATCH — FIND PLAYERS / WAITING ROOM (Stitch #32 v2)
  // ===========================================================================
  Widget _buildWaitingRoomView(ColorScheme cs) {
    final allJoined = _joinedPlayersCount >= 5;

    return Column(
      children: [
        // Top Bar (Back returns to Main Lobby)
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
                tooltip: 'Back to Study Match',
                onTap: _cancelToMainLobby,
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
                // Round Format Header (matches Stitch #32 v2)
                Center(
                  child: Text(
                    '10-Item Quiz',
                    style: BloomTypography.titleMd(color: cs.secondary),
                  ),
                ),
                const SizedBox(height: BloomSpacing.xs),
                const Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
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
                if (_isSearching) ...[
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
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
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
                          onPressed: _cancelToMainLobby,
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
                ] else if (allJoined) ...[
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
                            _youReadyConfirmed
                                ? 'All 5 players ready! Tap Start 10-Item Quiz.'
                                : '5 players found! Tap Ready to lock in.',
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
                                  : 'Finding learner #${i + 1}...',
                              subtitle: joined
                                  ? p.subtitle
                                  : 'Matching your LPT track',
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

        // Bottom CTA: While searching -> Start Now (Host) + Cancel; Once full -> Ready -> Start
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
            BloomSpacing.pageMargin,
            BloomSpacing.md,
          ),
          child: _isSearching
              ? Column(
                  children: [
                    if (_isRoomHost) ...[
                      SizedBox(
                        height: 48,
                        child: BloomPrimaryButton(
                          label: 'Start Now (Fill Open Seats with Bots)',
                          icon: Icons.play_arrow_rounded,
                          onPressed: _hostLaunchLiveQuiz,
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.xs),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _cancelToMainLobby,
                        icon: const Icon(Icons.close_rounded, size: 19),
                        label: const Text('Cancel Matchmaking'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: cs.surfaceContainerLowest,
                          foregroundColor: BloomColors.error,
                          side: BorderSide(
                            color: BloomColors.error.withValues(alpha: 0.45),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : (!_youReadyConfirmed
                  ? Column(
                      children: [
                        SizedBox(
                          height: 48,
                          child: BloomPrimaryButton(
                            label: _isReadyingUp ? 'Readying up...' : 'Ready',
                            icon: Icons.check_circle_outline_rounded,
                            onPressed:
                                _isReadyingUp ? null : _confirmReadyInRoom,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: _cancelToMainLobby,
                          style: TextButton.styleFrom(
                            foregroundColor: cs.onSurfaceVariant,
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Cancel'),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isRoomHost ? _hostLaunchLiveQuiz : null,
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: Text(
                          _isRoomHost
                              ? 'Start 10-Item Quiz'
                              : 'Waiting for host to start...',
                        ),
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
                    )),
        ),
      ],
    );
  }

  // ===========================================================================
  // STAGE 3: STUDY MATCH — LIVE QUIZ (5E / 3M / 2H)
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
                      color: _questionLocked
                          ? BloomColors.successContainer
                          : (isUrgent
                              ? BloomColors.errorContainer
                              : cs.primaryContainer),
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _questionLocked
                              ? Icons.visibility_outlined
                              : Icons.timer_outlined,
                          size: 15,
                          color: _questionLocked
                              ? BloomColors.onSuccessContainer
                              : (isUrgent
                                  ? BloomColors.onErrorContainer
                                  : cs.secondary),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _questionLocked
                              ? 'Reveal ${_revealSecondsLeft}s'
                              : '00:${_secondsLeft.toString().padLeft(2, '0')}',
                          style: BloomTypography.labelMd(
                            color: _questionLocked
                                ? BloomColors.onSuccessContainer
                                : (isUrgent
                                    ? BloomColors.onErrorContainer
                                    : cs.onPrimaryContainer),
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
                          onTap: () => _selectOptionDuringCountdown(idx),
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
                              color: (_selectedOption == q.correctIndex)
                                  ? BloomColors.successContainer
                                  : BloomColors.errorContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                            ),
                            child: Text(
                              _lastScoreBreakdown!,
                              style: BloomTypography.labelSm(
                                color: (_selectedOption == q.correctIndex)
                                    ? BloomColors.onSuccessContainer
                                    : BloomColors.onErrorContainer,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          _selectedOption == null
                              ? 'Time\'s up! ${q.rationale}'
                              : (_selectedOption == q.correctIndex
                                  ? 'Correct! ${q.rationale}'
                                  : q.rationale),
                          style: BloomTypography.bodyMd(
                            color: (_selectedOption == q.correctIndex)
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

        // Bottom Synchronized Status Bar (No manual Next button!)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
            BloomSpacing.pageMargin,
            BloomSpacing.md,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: _questionLocked
                  ? cs.secondary
                  : (_selectedOption != null
                      ? cs.primaryContainer
                      : cs.surfaceContainerLowest),
              borderRadius: BorderRadius.circular(BloomRadius.full),
              border: Border.all(
                color: _questionLocked
                    ? cs.secondary
                    : (_selectedOption != null
                        ? BloomColors.primary
                        : cs.outlineVariant),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _questionLocked
                      ? (isLast
                          ? Icons.emoji_events_rounded
                          : Icons.autorenew_rounded)
                      : (_selectedOption != null
                          ? Icons.check_circle_outline_rounded
                          : Icons.touch_app_outlined),
                  size: 18,
                  color: _questionLocked ? BloomColors.primary : cs.secondary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _questionLocked
                        ? (isLast
                            ? 'Match results in ${_revealSecondsLeft}s...'
                            : 'Next question in ${_revealSecondsLeft}s...')
                        : (_selectedOption != null
                            ? 'Answer selected • You can change until 00:00'
                            : 'Select an answer before 00:00'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.labelMd(
                      color: _questionLocked ? Colors.white : cs.secondary,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // STAGE 4: STUDY MATCH — RESULT & REMATCH (Stitch #34)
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
                tooltip: 'Back to Study Match Lobby',
                onTap: _cancelToMainLobby,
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
                  onPressed: _cancelToMainLobby,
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

class _RecordMetricTile extends StatelessWidget {
  const _RecordMetricTile({
    required this.label,
    required this.value,
    this.highlightValue = false,
  });

  final String label;
  final String value;
  final bool highlightValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: BloomTypography.labelSm(
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: BloomTypography.headlineLg(
              color: highlightValue ? BloomColors.primary : Colors.white,
            ).copyWith(
              fontSize: 24,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComingSoonModeCard extends StatelessWidget {
  const _ComingSoonModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Opacity(
      opacity: 0.70,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(BloomRadius.xl),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(BloomRadius.md),
              ),
              child: Icon(icon, size: 21, color: cs.onSurfaceVariant),
            ),
            const SizedBox(width: BloomSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: BloomTypography.titleMd(color: cs.secondary),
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
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(BloomRadius.full),
              ),
              child: Text(
                'Coming Soon',
                style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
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
    } else if (isSelected) {
      bg = cs.primaryContainer;
      border = cs.secondary;
      fg = cs.secondary;
      weight = FontWeight.w600;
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
