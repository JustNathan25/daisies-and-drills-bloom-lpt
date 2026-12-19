import 'package:supabase_flutter/supabase_flutter.dart';

/// Immutable snapshot of a live Supabase Study Match room.
class StudyMatchRoomRecord {
  const StudyMatchRoomRecord({
    required this.id,
    required this.hostUserId,
    required this.status,
    required this.maxPlayers,
    required this.questionIds,
    this.startedAt,
  });

  final String id;
  final String hostUserId;
  final String status;
  final int maxPlayers;
  final List<String> questionIds;
  final DateTime? startedAt;

  factory StudyMatchRoomRecord.fromJson(Map<String, dynamic> json) {
    final rawIds = json['question_ids'];
    final ids = rawIds is List
        ? rawIds.map((e) => e.toString()).toList(growable: false)
        : const <String>[];
    final startedRaw = json['started_at'];
    return StudyMatchRoomRecord(
      id: (json['id'] ?? '').toString(),
      hostUserId: (json['host_user_id'] ?? '').toString(),
      status: (json['status'] ?? 'waiting').toString(),
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? 5,
      questionIds: ids,
      startedAt: startedRaw is String ? DateTime.tryParse(startedRaw) : null,
    );
  }
}

/// Real human participant row inside `public.study_match_players`.
class StudyMatchPlayerRecord {
  const StudyMatchPlayerRecord({
    required this.roomId,
    required this.userId,
    required this.displayName,
    required this.initials,
    required this.trackLabel,
    required this.isReady,
    required this.score,
    required this.correctCount,
    required this.streak,
  });

  final String roomId;
  final String userId;
  final String displayName;
  final String initials;
  final String trackLabel;
  final bool isReady;
  final int score;
  final int correctCount;
  final int streak;

  factory StudyMatchPlayerRecord.fromJson(Map<String, dynamic> json) {
    return StudyMatchPlayerRecord(
      roomId: (json['room_id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      displayName: (json['display_name'] ?? 'Learner').toString(),
      initials: (json['initials'] ?? 'LP').toString(),
      trackLabel: (json['track_label'] ?? 'LPT').toString(),
      isReady: json['is_ready'] == true,
      score: (json['score'] as num?)?.toInt() ?? 0,
      correctCount: (json['correct_count'] as num?)?.toInt() ?? 0,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Live Broadcast score packet exchanged between real players at each reveal.
class StudyMatchScoreBroadcast {
  const StudyMatchScoreBroadcast({
    required this.userId,
    required this.score,
    required this.delta,
    required this.correctCount,
    required this.streak,
    required this.questionIndex,
  });

  final String userId;
  final int score;
  final int delta;
  final int correctCount;
  final int streak;
  final int questionIndex;

  factory StudyMatchScoreBroadcast.fromPayload(Map<String, dynamic> payload) {
    return StudyMatchScoreBroadcast(
      userId: (payload['user_id'] ?? '').toString(),
      score: (payload['score'] as num?)?.toInt() ?? 0,
      delta: (payload['delta'] as num?)?.toInt() ?? 0,
      correctCount: (payload['correct_count'] as num?)?.toInt() ?? 0,
      streak: (payload['streak'] as num?)?.toInt() ?? 0,
      questionIndex: (payload['question_index'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Handles real-time 5-player Study Match rooms over Supabase Postgres +
/// Realtime Broadcast channels with zero extra backend server required.
class StudyMatchRealtimeService {
  StudyMatchRealtimeService._();

  static SupabaseClient? _clientOrNull() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static String? get currentUserId => _clientOrNull()?.auth.currentUser?.id;

  /// Joins an open waiting room (<5 players, <90s old) or atomically creates
  /// a fresh room with [proposedQuestionIds]. Returns null if offline/unauthed.
  static Future<StudyMatchRoomRecord?> joinOrCreateRoom({
    required String displayName,
    required String initials,
    required String trackLabel,
    required List<String> proposedQuestionIds,
  }) async {
    final client = _clientOrNull();
    if (client == null || client.auth.currentUser == null) return null;
    try {
      final res = await client.rpc(
        'join_or_create_study_match_room',
        params: {
          'p_display_name': displayName,
          'p_initials': initials,
          'p_track_label': trackLabel,
          'p_question_ids': proposedQuestionIds,
        },
      );
      if (res is Map<String, dynamic>) {
        return StudyMatchRoomRecord.fromJson(res);
      }
      if (res is List && res.isNotEmpty && res.first is Map<String, dynamic>) {
        return StudyMatchRoomRecord.fromJson(res.first as Map<String, dynamic>);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Fetches all real human players currently in [roomId], ordered by join time.
  static Future<List<StudyMatchPlayerRecord>> fetchPlayers(
    String roomId,
  ) async {
    final client = _clientOrNull();
    if (client == null) return const [];
    try {
      final rows = await client
          .from('study_match_players')
          .select()
          .eq('room_id', roomId)
          .order('joined_at', ascending: true);
      return (rows as List)
          .whereType<Map<String, dynamic>>()
          .map(StudyMatchPlayerRecord.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  /// Updates the current player's Ready status in the lobby.
  static Future<void> setReady(String roomId, bool isReady) async {
    final client = _clientOrNull();
    final uid = client?.auth.currentUser?.id;
    if (client == null || uid == null) return;
    try {
      await client
          .from('study_match_players')
          .update({'is_ready': isReady})
          .eq('room_id', roomId)
          .eq('user_id', uid);
    } catch (_) {}
  }

  /// Host transitions the room to `in_progress` and broadcasts an instant
  /// `match_start` signal (including shared [questionIds]) to all peers.
  static Future<void> hostStartMatch({
    required String roomId,
    required RealtimeChannel? channel,
    List<String> questionIds = const [],
  }) async {
    final client = _clientOrNull();
    final uid = client?.auth.currentUser?.id;
    if (client == null || uid == null) return;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    try {
      await client
          .from('study_match_rooms')
          .update({
            'status': 'in_progress',
            'started_at': nowIso,
            'updated_at': nowIso,
          })
          .eq('id', roomId)
          .eq('host_user_id', uid);
    } catch (_) {}

    if (channel != null) {
      try {
        await channel.sendBroadcastMessage(
          event: 'match_start',
          payload: {
            'room_id': roomId,
            'started_at': nowIso,
            if (questionIds.isNotEmpty) 'question_ids': questionIds,
          },
        );
      } catch (_) {}
    }
  }

  /// Broadcasts the current player's score immediately to all room peers and
  /// persists it to `study_match_players`.
  static Future<void> publishScore({
    required String roomId,
    required RealtimeChannel? channel,
    required int score,
    required int delta,
    required int correctCount,
    required int streak,
    required int questionIndex,
  }) async {
    final client = _clientOrNull();
    final uid = client?.auth.currentUser?.id;
    if (client == null || uid == null) return;

    if (channel != null) {
      try {
        await channel.sendBroadcastMessage(
          event: 'score_update',
          payload: {
            'user_id': uid,
            'score': score,
            'delta': delta,
            'correct_count': correctCount,
            'streak': streak,
            'question_index': questionIndex,
          },
        );
      } catch (_) {}
    }

    try {
      await client
          .from('study_match_players')
          .update({
            'score': score,
            'correct_count': correctCount,
            'streak': streak,
          })
          .eq('room_id', roomId)
          .eq('user_id', uid);
    } catch (_) {}
  }

  /// Marks the room finished (host only) once Q10 completes.
  static Future<void> finishRoom(String roomId) async {
    final client = _clientOrNull();
    final uid = client?.auth.currentUser?.id;
    if (client == null || uid == null) return;
    try {
      await client
          .from('study_match_rooms')
          .update({
            'status': 'finished',
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', roomId)
          .eq('host_user_id', uid);
    } catch (_) {}
  }

  /// Removes the current player from [roomId]. If the host cancels while still
  /// waiting, cancels the room so other players aren't stuck in a dead lobby.
  static Future<void> leaveRoom({
    required String roomId,
    required bool isHost,
    required bool wasWaiting,
  }) async {
    final client = _clientOrNull();
    final uid = client?.auth.currentUser?.id;
    if (client == null || uid == null) return;
    try {
      await client
          .from('study_match_players')
          .delete()
          .eq('room_id', roomId)
          .eq('user_id', uid);
      if (isHost && wasWaiting) {
        await client
            .from('study_match_rooms')
            .update({
              'status': 'cancelled',
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('id', roomId)
            .eq('host_user_id', uid);
      }
    } catch (_) {}
  }

  /// Subscribes to live Postgres + Broadcast events for a single match room.
  static RealtimeChannel? subscribeToRoom({
    required String roomId,
    required void Function() onPlayersDirty,
    required void Function(StudyMatchRoomRecord room) onRoomUpdated,
    required void Function(List<String> questionIds) onMatchStartBroadcast,
    required void Function(StudyMatchScoreBroadcast score) onScoreBroadcast,
  }) {
    final client = _clientOrNull();
    if (client == null) return null;
    try {
      final channel = client.channel(
        'study_match_room_$roomId',
        opts: const RealtimeChannelConfig(self: false),
      );
      channel
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'study_match_players',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'room_id',
              value: roomId,
            ),
            callback: (_) => onPlayersDirty(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'study_match_rooms',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: roomId,
            ),
            callback: (payload) {
              if (payload.newRecord.isNotEmpty) {
                onRoomUpdated(StudyMatchRoomRecord.fromJson(payload.newRecord));
              }
            },
          )
          .onBroadcast(
            event: 'match_start',
            callback: (payload) {
              final rawIds = payload['question_ids'];
              final ids = rawIds is List
                  ? rawIds.map((e) => e.toString()).toList(growable: false)
                  : const <String>[];
              onMatchStartBroadcast(ids);
            },
          )
          .onBroadcast(
            event: 'score_update',
            callback: (payload) {
              onScoreBroadcast(StudyMatchScoreBroadcast.fromPayload(payload));
            },
          )
          .subscribe();
      return channel;
    } catch (_) {
      return null;
    }
  }

  static void removeChannel(RealtimeChannel? channel) {
    if (channel == null) return;
    try {
      _clientOrNull()?.removeChannel(channel);
    } catch (_) {}
  }
}
