import 'dart:convert';

import 'package:ecomind_parents/features/gamification/domain/ranking.dart';
import 'package:ecomind_parents/features/gamification/infrastructure/ranking_repository.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/family_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late _Sessions sessions;
  late RankingRepository repository;

  setUp(() {
    sessions = _Sessions(
      Session(
        accessToken: 'test-token',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
        accountId: 100,
      ),
    );
    repository = RankingRepository(sessions: sessions, families: FamilyApi());
  });

  test('a recent activity in an unfinished quest grants access', () async {
    final paths = <Uri>[];
    final result = await http.runWithClient(
      () => repository.load(RankingType.local, RankingPeriod.allTime),
      () => MockClient((request) async {
        paths.add(request.url);
        expect(request.headers['authorization'], 'Bearer test-token');
        final path = request.url.path;
        if (path.contains('/quest-users/me/status/')) {
          return _response(path.endsWith('/IN_PROGRESS') ? [_assignment] : []);
        }
        if (path.endsWith('/activity-users/quest-user/1')) {
          return _response([
            {'progress': 100, 'endDate': _daysAgo(0)},
          ]);
        }
        if (path.endsWith('/LOCAL/participants')) {
          return _page(0, [_participant(100, 'Alex', 15)]);
        }
        fail('Unexpected request: ${request.url}');
      }),
    );
    expect(result.hasRecentActivity, isTrue);
    expect(result.currentEntry?.position, 1);
    expect(result.currentEntry?.ecopoints, 15);
    expect(paths.any((uri) => uri.path.endsWith('/transactions')), isFalse);
  });

  test('old or unfinished activities do not unlock the ranking', () async {
    final result = await http.runWithClient(
      () => repository.load(RankingType.global, RankingPeriod.allTime),
      () => MockClient((request) async {
        final path = request.url.path;
        if (path.contains('/quest-users/me/status/')) {
          return _response(path.endsWith('/IN_PROGRESS') ? [_assignment] : []);
        }
        if (path.endsWith('/activity-users/quest-user/1')) {
          return _response([
            {'progress': 100, 'endDate': _daysAgo(7)},
            {'progress': 99, 'endDate': _daysAgo(0)},
          ]);
        }
        fail('A locked ranking should not load participants: $path');
      }),
    );
    expect(result.hasRecentActivity, isFalse);
    expect(result.entries, isEmpty);
  });

  test('family period aggregates both pages and preserves own rank', () async {
    final result = await http.runWithClient(
      () => repository.load(RankingType.families, RankingPeriod.weekly),
      () => MockClient((request) async {
        final path = request.url.path;
        if (path.contains('/quest-users/me/status/')) {
          return _response(path.endsWith('/IN_PROGRESS') ? [_assignment] : []);
        }
        if (path.endsWith('/activity-users/quest-user/1')) {
          return _response([
            {'progress': 100, 'endDate': _daysAgo(6)},
          ]);
        }
        if (path.endsWith('/family_user')) {
          expect(request.url.queryParameters['user_id'], '100');
          return _response([
            {'id': 1, 'userId': 100, 'familyId': 21, 'familyRole': 'PARENT'},
          ]);
        }
        final query = request.url.queryParameters;
        final first = query['page'] == '0';
        if (path.endsWith('/FAMILIES/participants')) {
          return first
              ? _page(0, [
                  for (var id = 1; id <= 20; id++)
                    _participant(id, 'Family $id', 400 - id),
                ], hasNext: true)
              : _page(1, [_participant(21, 'Own family', 999)]);
        }
        if (path.endsWith('/FAMILIES/transactions')) {
          expect(query['from'], endsWith('Z'));
          expect(query['to'], endsWith('Z'));
          return first
              ? _page(0, [
                  for (var id = 1; id <= 20; id++) _transaction(id, 120 - id),
                ], hasNext: true)
              : _page(1, [_transaction(21, 7)]);
        }
        fail('Unexpected request: ${request.url}');
      }),
    );
    expect(result.entries, hasLength(20));
    expect(result.entries.first.ecopoints, 119);
    expect(result.currentEntry?.name, 'Own family');
    expect(result.currentEntry?.ecopoints, 7);
    expect(result.currentEntry?.position, 21);
  });
}

final _assignment = {'id': 1, 'questId': 1, 'status': 'IN_PROGRESS'};

String _daysAgo(int days) {
  final utc = DateTime.now().toUtc();
  return DateTime.utc(
    utc.year,
    utc.month,
    utc.day - days,
  ).toIso8601String().split('T').first;
}

Map<String, Object> _participant(int id, String name, int points) => {
  'beneficiaryId': id,
  'displayName': name,
  'totalEcopoints': points,
};

Map<String, Object> _transaction(int id, int points) => {
  'id': 'transaction-$id',
  'beneficiaryId': id,
  'ecopoints': points,
};

http.Response _response(Object payload) => http.Response(
  jsonEncode(payload),
  200,
  headers: {'content-type': 'application/json'},
);

http.Response _page(int page, List<Object> items, {bool hasNext = false}) =>
    _response({'items': items, 'page': page, 'size': 100, 'hasNext': hasNext});

class _Sessions implements SessionRepository {
  _Sessions(this.session);

  Session? session;

  @override
  Future<Session?> getSession() async => session;

  @override
  Future<void> saveSession(Session session) async => this.session = session;

  @override
  Future<void> clearSession() async => session = null;
}
