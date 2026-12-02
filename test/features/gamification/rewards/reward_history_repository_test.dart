import 'dart:convert';
import 'dart:io';

import 'package:ecomind_parents/features/gamification/rewards/domain/reward_date_range.dart';
import 'package:ecomind_parents/features/gamification/rewards/domain/reward_history_repository.dart';
import 'package:ecomind_parents/features/gamification/rewards/infrastructure/remote/reward_history_api.dart';
import 'package:ecomind_parents/features/gamification/rewards/infrastructure/reward_history_repository_impl.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/minigame_reward_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quests_http_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _token = 'flutter-test-token';
final _range = RewardDateRange(DateTime(2024, 12, 31), DateTime(2024, 12, 31));

void main() {
  test('uses inclusive local days across a leap day and a year boundary', () {
    final leapDay = RewardDateRange(
      DateTime(2024, 2, 29, 13),
      DateTime(2024, 2, 29, 22),
    );
    expect(leapDay.fromUtc, DateTime(2024, 2, 29).toUtc());
    expect(leapDay.toUtc, DateTime(2024, 3, 1).toUtc());
    expect(_range.toUtc, DateTime(2025, 1, 1).toUtc());
    expect(
      () => RewardDateRange(DateTime(2024, 3, 1), DateTime(2024, 2, 29)),
      throwsArgumentError,
    );
    final initial = RewardDateRange.lastThirtyDays(DateTime(2024, 3, 1, 9));
    expect(initial.start, DateTime(2024, 2, 1));
    expect(initial.end, DateTime(2024, 3, 1));
  });

  test('stops an open date range at the first page cutoff', () async {
    final repo = _repository(_activeSession());
    final cutoff = DateTime(2024, 12, 31, 14);
    await http.runWithClient(
      () => repo.getPage(_range, 1, asOf: cutoff),
      () => MockClient((request) async {
        expect(
          request.url.queryParameters['from'],
          _range.fromUtc.toIso8601String(),
        );
        expect(
          request.url.queryParameters['to'],
          cutoff.toUtc().toIso8601String(),
        );
        return http.Response(
          '{"items":[],"page":1,"size":20,"hasNext":false}',
          200,
        );
      }),
    );
  });

  test('builds exact UTC bounds on the spring DST transition', () {
    final transition = RewardDateRange(
      DateTime(2026, 3, 8),
      DateTime(2026, 3, 8),
    );
    expect(transition.fromUtc, DateTime.utc(2026, 3, 8, 5));
    expect(transition.toUtc, DateTime.utc(2026, 3, 9, 4));
    expect(transition.toUtc.difference(transition.fromUtc).inHours, 23);
  }, skip: Platform.environment['TZ'] != 'America/New_York');

  test(
    'reads private pages with Bearer and maps the entire resource',
    () async {
      final requests = <http.Request>[];
      final repo = _repository(_activeSession());
      await http.runWithClient(
        () async {
          final first = await repo.getPage(_range, 0);
          final second = await repo.getPage(_range, 1);

          expect(first.hasNext, isTrue);
          expect(first.page, 0);
          expect(first.size, 20);
          final item = first.items.single;
          expect(item.id, '11111111-1111-4111-8111-111111111111');
          expect(item.source, (
            type: 'QUEST',
            executionId: '22222222-2222-4222-8222-222222222222',
          ));
          expect(item.beneficiary, (type: 'USER', id: 42));
          expect(item.baseReward, (ecopoints: 5, gems: 0));
          expect(item.grantedReward, (ecopoints: 10, gems: 2));
          expect(item.occurredAt, _range.fromUtc);
          expect(second.page, 1);
          expect(second.hasNext, isFalse);
          expect(second.items, isEmpty);
        },
        () => MockClient((request) async {
          requests.add(request);
          final page = int.parse(request.url.queryParameters['page']!);
          return http.Response(
            jsonEncode({
              'items': [
                if (page == 0)
                  {
                    'id': '11111111-1111-4111-8111-111111111111',
                    'source': {
                      'type': 'QUEST',
                      'executionId': '22222222-2222-4222-8222-222222222222',
                    },
                    'beneficiary': {'type': 'USER', 'id': 42},
                    'baseReward': {'ecopoints': 5, 'gems': 0},
                    'grantedReward': {'ecopoints': 10, 'gems': 2},
                    'occurredAt': _range.fromUtc.toIso8601String(),
                  },
              ],
              'page': page,
              'size': 20,
              'hasNext': page == 0,
            }),
            200,
          );
        }),
      );

      expect(requests, hasLength(2));
      for (final (page, request) in requests.indexed) {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/gamification/rewards');
        expect(request.headers['authorization'], 'Bearer $_token');
        // Beneficiary and size use the server defaults.
        expect(request.url.queryParameters, {
          'from': DateTime(2024, 12, 31).toUtc().toIso8601String(),
          'to': DateTime(2025, 1, 1).toUtc().toIso8601String(),
          'page': '$page',
        });
      }
    },
  );

  for (final (status, failure) in [
    (401, RewardHistoryFailure.sessionExpired),
    (403, RewardHistoryFailure.forbidden),
    (400, RewardHistoryFailure.invalidRange),
    (422, RewardHistoryFailure.invalidRange),
    (500, RewardHistoryFailure.unavailable),
  ]) {
    test('maps HTTP $status to $failure', () async {
      await http.runWithClient(
        () => expectLater(
          _repository(_activeSession()).getPage(_range, 0),
          throwsA(_failsWith(failure)),
        ),
        () => MockClient((_) async => http.Response('{"code":"TEST"}', status)),
      );
    });
  }

  test('rejects missing or locally expired sessions before HTTP', () async {
    final expired = Session(
      accessToken: _token,
      expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
      accountId: 42,
    );
    for (final session in [null, expired]) {
      await http.runWithClient(
        () => expectLater(
          _repository(session).getPage(_range, 0),
          throwsA(_failsWith(RewardHistoryFailure.sessionExpired)),
        ),
        () => throw StateError('Request must not start'),
      );
    }
  });

  test('reports network failures and mismatched pages', () async {
    final repo = _repository(_activeSession());
    await http.runWithClient(
      () => expectLater(
        repo.getPage(_range, 0),
        throwsA(_failsWith(RewardHistoryFailure.connection)),
      ),
      () => MockClient((_) async => throw http.ClientException('Offline')),
    );
    await http.runWithClient(
      () => expectLater(
        repo.getPage(_range, 0),
        throwsA(_failsWith(RewardHistoryFailure.unavailable)),
      ),
      () => MockClient(
        (_) async => http.Response(
          '{"items":[],"page":1,"size":20,"hasNext":false}',
          200,
        ),
      ),
    );
  });
}

Matcher _failsWith(RewardHistoryFailure failure) =>
    isA<RewardHistoryException>().having(
      (error) => error.failure,
      'failure',
      failure,
    );

Session _activeSession() => Session(
  accessToken: _token,
  expiresAt: DateTime.now().add(const Duration(hours: 1)),
  accountId: 42,
);

RewardHistoryRepository _repository(Session? session) =>
    RewardHistoryRepositoryImpl(
      api: RewardHistoryApi(
        rewards: MinigameRewardApi(client: QuestsHttpClient()),
      ),
      sessionRepository: _SessionRepository(session),
    );

class _SessionRepository implements SessionRepository {
  _SessionRepository(this.session);

  Session? session;

  @override
  Future<Session?> getSession() async => session;

  @override
  Future<void> saveSession(Session session) async => this.session = session;

  @override
  Future<void> clearSession() async => session = null;
}
