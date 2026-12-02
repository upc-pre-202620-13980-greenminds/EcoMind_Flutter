import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../domain/minigame.dart';
import '../domain/minigame_repository.dart';
import 'mappers/minigame_mapper.dart';
import 'quests_request_guard.dart';
import 'remote/minigame_api.dart';
import 'remote/minigame_reward_api.dart';

class MinigameRepositoryImpl implements MinigameRepository {
  MinigameRepositoryImpl({
    required this.api,
    required this.rewards,
    required this.sessionRepository,
  });
  final MinigameApi api;
  final MinigameRewardApi rewards;
  final SessionRepository sessionRepository;

  Future<List<MinigameAttempt>> _attempts(String token, int gameId) async =>
      (await api.attempts(
        token,
        gameId,
      )).map((e) => minigameAttemptFromJson(e)).toList();
  @override
  Future<Minigame> getMinigame(int id) => guardQuestsRequest(
    sessionRepository,
    (s) async => minigameFromJson(await api.get(s.accessToken, id)),
  );
  @override
  Future<List<MinigameAttempt>> attempts(int minigameId) => guardQuestsRequest(
    sessionRepository,
    (s) => _attempts(s.accessToken, minigameId),
  );
  @override
  Future<MinigameAttempt> start(int questId, int minigameId) =>
      guardQuestsRequest(sessionRepository, (s) async {
        try {
          return minigameAttemptFromJson(
            await api.start(s.accessToken, questId),
          );
        } on ApiException catch (error) {
          if (error.statusCode != 409) rethrow;
          for (final a in await _attempts(s.accessToken, minigameId)) {
            if (a.questId == questId && a.status == 'STARTED') return a;
          }
          rethrow;
        }
      });
  @override
  Future<MinigameAttempt> finish(int attemptId, int minigameId, int score) =>
      guardQuestsRequest(sessionRepository, (s) async {
        try {
          return minigameAttemptFromJson(
            await api.finish(s.accessToken, attemptId, score),
          );
        } on ApiException catch (error) {
          if (error.statusCode != 422) rethrow;
          for (final a in await _attempts(s.accessToken, minigameId)) {
            if (a.id == attemptId && a.status == 'COMPLETED') return a;
          }
          rethrow;
        }
      });
  @override
  Future<void> cancel(int attemptId, int minigameId) =>
      guardQuestsRequest(sessionRepository, (s) async {
        try {
          await api.cancel(s.accessToken, attemptId);
        } on ApiException catch (error) {
          if (error.statusCode != 422) rethrow;
          if (!(await _attempts(
            s.accessToken,
            minigameId,
          )).any((a) => a.id == attemptId && a.status == 'CANCELLED')) {
            rethrow;
          }
        }
      });

  @override
  Future<MinigameReward?> rewardFor(
    MinigameAttempt attempt,
  ) => guardQuestsRequest(sessionRepository, (s) async {
    final end = attempt.endDate?.toUtc();
    if (end == null || attempt.successful != true) return null;
    // Same completion identity as Java UUID.nameUUIDFromBytes in Gamification.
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
      final result = await rewards.history(
        s.accessToken,
        from: end.subtract(const Duration(seconds: 1)),
        to: end.add(const Duration(seconds: 1)),
        page: page++,
      );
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
  });
}
