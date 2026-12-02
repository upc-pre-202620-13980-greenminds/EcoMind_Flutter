import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/minigame.dart';
import 'package:http/http.dart' as http;

class MinigameRepository {
  MinigameRepository({required SessionRepository sessionRepository})
    : _sessions = sessionRepository;

  final SessionRepository _sessions;

  Future<dynamic> _request(
    String path, {
    Map<String, String>? query,
    Map<String, Object>? body,
  }) async {
    final session = await _sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw const ApiException(
        statusCode: 401,
        code: 'UNAUTHORIZED',
        message: '',
      );
    }
    final uri = ApiConfig.uri('/api/v1$path', query);
    final headers = {'Authorization': 'Bearer ${session.accessToken}'};
    final response =
        await (body == null
                ? http.get(uri, headers: headers)
                : http.post(
                    uri,
                    headers: {...headers, 'Content-Type': 'application/json'},
                    body: jsonEncode(body),
                  ))
            .timeout(ApiConfig.timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }
    return response.bodyBytes.isEmpty
        ? null
        : jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<Minigame> getMinigame(int id) async {
    final json = await _request('/minigames/$id') as Map<String, dynamic>;
    return Minigame(
      url: json['url'] as String,
      minScore:
          (json['completionRules'] as Map<String, dynamic>?)?['minScore']
              as int?,
    );
  }

  Future<List<MinigameAttempt>> attempts(int minigameId) async =>
      (await _request(
            '/minigame-attempts',
            query: {'minigameId': '$minigameId'},
          ) as List)
          .map((e) => MinigameAttempt.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<MinigameAttempt> start(int questId, int minigameId) async {
    try {
      return MinigameAttempt.fromJson(
        await _request('/minigame-attempts', body: {'questId': questId}),
      );
    } on ApiException catch (error) {
      if (error.statusCode != 409) rethrow;
      for (final attempt in await attempts(minigameId)) {
        if (attempt.questId == questId && attempt.status == 'STARTED') {
          return attempt;
        }
      }
      rethrow;
    }
  }

  Future<MinigameAttempt> finish(
    int attemptId,
    int minigameId,
    int score,
  ) async {
    try {
      return MinigameAttempt.fromJson(
        await _request(
          '/minigame-attempts/$attemptId/finish',
          body: {'score': score},
        ),
      );
    } on ApiException catch (error) {
      // A retry can arrive after the original result was committed.
      if (error.statusCode != 422) rethrow;
      for (final attempt in await attempts(minigameId)) {
        if (attempt.id == attemptId && attempt.status == 'COMPLETED') {
          return attempt;
        }
      }
      rethrow;
    }
  }

  Future<void> cancel(int attemptId, int minigameId) async {
    try {
      await _request('/minigame-attempts/$attemptId/cancel', body: const {});
    } on ApiException catch (error) {
      if (error.statusCode != 422) rethrow;
      if (!(await attempts(minigameId))
          .any((a) => a.id == attemptId && a.status == 'CANCELLED')) {
        rethrow;
      }
    }
  }

  Future<MinigameReward?> rewardFor(MinigameAttempt attempt) async {
    final end = attempt.endDate?.toUtc();
    if (end == null || attempt.successful != true) return null;
    // Match Java UUID.nameUUIDFromBytes used by the backend's completion event.
    final bytes = md5
        .convert(utf8.encode('minigame-attempt:${attempt.id}'))
        .bytes
        .toList();
    bytes[6] = (bytes[6] & 0x0f) | 0x30;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final executionId =
        '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
    var page = 0;
    while (true) {
      final result = await _request(
        '/gamification/rewards',
        query: {
          'from': end.subtract(const Duration(seconds: 1)).toIso8601String(),
          'to': end.add(const Duration(seconds: 1)).toIso8601String(),
          'page': '${page++}',
        },
      ) as Map<String, dynamic>;
      for (final entry in result['items'] as List) {
        if (entry['source']['type'] == 'MINIGAME' &&
            entry['source']['executionId'] == executionId) {
          final reward = entry['grantedReward'];
          return (
            ecopoints: reward['ecopoints'] as int,
            gems: reward['gems'] as int,
          );
        }
      }
      if (result['hasNext'] != true) return null;
    }
  }
}
