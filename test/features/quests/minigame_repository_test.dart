import 'package:ecomind_parents/features/quests/infrastructure/remote/quest_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/minigame_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/minigame_reward_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quests_http_client.dart';
import 'package:ecomind_parents/features/quests/infrastructure/mappers/minigame_mapper.dart';

import 'dart:convert';

import 'package:ecomind_parents/features/quests/domain/quest_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/minigame.dart';
import 'package:ecomind_parents/features/quests/infrastructure/minigame_repository_impl.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final repository = MinigameRepositoryImpl(
    api: MinigameApi(client: QuestsHttpClient()),
    rewards: MinigameRewardApi(client: QuestsHttpClient()),
    sessionRepository: TestSessions(),
  );
  test(
    'catalog retains the minigame ID and both Android routes are supported',
    () async {
      await http.runWithClient(
        () async {
          final quests = await QuestRepositoryImpl(
            api: QuestApi(client: QuestsHttpClient()),
            sessionRepository: TestSessions(),
          ).getCatalog();
          expect(quests.single.minigameId, 8);
        },
        () => MockClient(
          (request) async => jsonResponse([
            {
              'id': 2,
              'title': 'Waste',
              'description': '',
              'type': 'MINIGAME',
              'minigameId': 8,
            },
          ]),
        ),
      );
      expect(
        const Minigame(
          url: '/games/collect-waste',
          minScore: 10,
        ).isCollectWaste,
        isTrue,
      );
      expect(
        const Minigame(
          url: '/games/recoge-residuos',
          minScore: 10,
        ).isCollectWaste,
        isTrue,
      );
      expect(
        const Minigame(url: '/games/other', minScore: 10).isCollectWaste,
        isFalse,
      );
      expect(
        const Minigame(
          url: '/games/collect-waste',
          minScore: null,
        ).isCollectWaste,
        isFalse,
      );
    },
  );

  test(
    'start, finish and cancel send authenticated Android contracts',
    () async {
      final requests = <http.Request>[];
      await http.runWithClient(
        () async {
          final game = await repository.getMinigame(8);
          expect(game.minScore, 10);
          expect((await repository.start(2, 8)).id, 3);
          final result = await repository.finish(3, 8, 12);
          expect(result.successful, isTrue);
          expect(result.score, 12);
          await repository.cancel(3, 8);
        },
        () => MockClient((request) async {
          requests.add(request);
          expect(request.headers['Authorization'], 'Bearer test');
          if (request.url.path.endsWith('/minigames/8')) {
            return jsonResponse({
              'url': '/games/collect-waste',
              'completionRules': {'minScore': 10},
            });
          }
          if (request.url.path.endsWith('/finish')) {
            expect(jsonDecode(request.body), {'score': 12});
            return jsonResponse(
              attemptJson(status: 'COMPLETED', score: 12, successful: true),
            );
          }
          if (request.url.path.endsWith('/cancel')) {
            return http.Response('', 204);
          }
          expect(jsonDecode(request.body), {'questId': 2});
          return jsonResponse(attemptJson(), 201);
        }),
      );
      expect(requests.map((r) => r.method), ['GET', 'POST', 'POST', 'POST']);
    },
  );

  test('conflict resumes only an active attempt for the same quest', () async {
    await http.runWithClient(
      () async {
        expect((await repository.start(2, 8)).id, 3);
        await expectLater(
          repository.start(99, 8),
          throwsA(isA<QuestException>()),
        );
      },
      () => MockClient(
        (request) async => request.method == 'POST'
            ? http.Response('{}', 409)
            : jsonResponse([
                attemptJson(),
                {...attemptJson(), 'id': 4, 'status': 'CANCELLED'},
              ]),
      ),
    );
  });

  test('finish and cancel recover committed operations after an invalid-state retry', () async {
    await http.runWithClient(
      () async {
        expect((await repository.finish(3, 8, 12)).score, 12);
        await repository.cancel(4, 8);
        await expectLater(
          repository.finish(5, 8, 12),
          throwsA(isA<QuestException>()),
        );
      },
      () => MockClient(
        (request) async => request.method == 'POST'
            ? http.Response('{}', 422)
            : jsonResponse([
                attemptJson(status: 'COMPLETED', score: 12, successful: true),
                {...attemptJson(), 'id': 4, 'status': 'CANCELLED'},
              ]),
      ),
    );
  });

  test('reward lookup matches the Java UUID, paginates, and distinguishes zero from pending', () async {
    final completed = minigameAttemptFromJson(
      attemptJson(status: 'COMPLETED', score: 12, successful: true),
    );
    final pages = <String>[];
    await http.runWithClient(
      () async {
        expect(await repository.rewardFor(completed), (ecopoints: 0, gems: 0));
        expect(pages, ['0', '1']);
      },
      () => MockClient((request) async {
        expect(request.url.queryParameters['from'], '2026-11-11T17:00:59.000Z');
        expect(request.url.queryParameters['to'], '2026-11-11T17:01:01.000Z');
        final page = request.url.queryParameters['page']!;
        pages.add(page);
        return jsonResponse({
          'hasNext': page == '0',
          'items': page == '0'
              ? []
              : [
                  {
                    'source': {
                      'type': 'MINIGAME',
                      'executionId': '933e4c6d-1176-3a55-8bfc-b863cc803270',
                    },
                    'grantedReward': {'ecopoints': 0, 'gems': 0},
                  },
                ],
        });
      }),
    );
    await http.runWithClient(
      () async {
        expect(await repository.rewardFor(completed), isNull);
      },
      () => MockClient(
        (_) async => jsonResponse({'hasNext': false, 'items': []}),
      ),
    );
  });

  test('expired sessions do not send requests', () async {
    final expired = MinigameRepositoryImpl(
      api: MinigameApi(client: QuestsHttpClient()),
      rewards: MinigameRewardApi(client: QuestsHttpClient()),
      sessionRepository: TestSessions(expired: true),
    );
    await http.runWithClient(
      () => expectLater(expired.start(2, 8), throwsA(isA<QuestException>())),
      () => MockClient(
        (_) async => throw StateError('Unexpected network request'),
      ),
    );
  });
}

Map<String, Object?> attemptJson({
  String status = 'STARTED',
  int? score,
  bool? successful,
}) => {
  'id': 3,
  'questId': 2,
  'status': status,
  'score': score,
  'successful': successful,
  'endDate': status == 'COMPLETED' ? '2026-11-11T12:01:00-05:00' : null,
};

http.Response jsonResponse(Object value, [int status = 200]) => http.Response(
  jsonEncode(value),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

class TestSessions implements SessionRepository {
  TestSessions({this.expired = false});
  final bool expired;
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'test',
    expiresAt: DateTime.now().add(Duration(hours: expired ? -1 : 1)),
    accountId: 1,
  );
  @override
  Future<void> saveSession(Session session) async {}
  @override
  Future<void> clearSession() async {}
}
