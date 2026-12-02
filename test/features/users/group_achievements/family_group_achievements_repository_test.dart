import 'dart:async';
import 'dart:convert';

import 'package:ecomind_parents/features/users/domain/family.dart';
import 'package:ecomind_parents/features/users/domain/family_repository.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/infrastructure/group_achievements/family_group_achievements_api.dart';
import 'package:ecomind_parents/features/users/infrastructure/group_achievements/family_group_achievements_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'group_achievements_fakes.dart';

void main() {
  test(
    'reads the current family by interface and does not guess a group',
    () async {
      final families = _FamilyRepository();
      final repository = FamilyGroupAchievementsRepository(
        families: families,
        sessions: TestSessions(),
        api: FamilyGroupAchievementsApi(
          client: MockClient((_) async => throw StateError('Unexpected HTTP')),
        ),
      );

      expect(await repository.getMyGroups(), isEmpty);
      families.family = Family(
        id: familyGroup.key.id,
        name: familyGroup.name,
        commitment: '',
        members: const [],
      );
      final group = (await repository.getMyGroups()).single;
      expect(group.key, familyGroup.key);
      expect(group.name, familyGroup.name);
      expect(
        () => repository.getAchievements(communityGroup.key),
        throwsUnsupportedError,
      );
    },
  );

  test(
    'paginates both reads and joins historical awards with scoped definitions',
    () async {
      final requested = <(String, String)>[];
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.headers['authorization'], 'Bearer test-token');
        final query = request.url.queryParameters;
        expect(query['size'], '100');
        requested.add((request.url.path, query['page']!));

        if (request.url.path ==
            '/api/v1/gamification/families/7/achievements') {
          expect(query['scope'], isNull);
          return _json(
            query['page'] == '0'
                ? List.generate(100, (index) => _award(index, 'historic'))
                : [_award(100, 'missing')],
          );
        }

        expect(request.url.path, '/api/v1/gamification/achievements');
        expect(query['scope'], 'FAMILY');
        return _json(
          query['page'] == '0'
              ? List.generate(100, (index) => _definition('inactive-$index'))
              : [
                  _definition('historic', name: 'Logro histórico'),
                  _definition('pending', active: true),
                  _definition('missing', scope: 'COMMUNITY', active: true),
                ],
        );
      });
      addTearDown(client.close);
      final repository = FamilyGroupAchievementsRepository(
        families: _FamilyRepository(),
        sessions: TestSessions(),
        api: FamilyGroupAchievementsApi(client: client),
      );

      final results = await repository.getAchievements(familyGroup.key);
      expect(requested, [
        ('/api/v1/gamification/families/7/achievements', '0'),
        ('/api/v1/gamification/families/7/achievements', '1'),
        ('/api/v1/gamification/achievements', '0'),
        ('/api/v1/gamification/achievements', '1'),
      ]);
      expect(results.where((result) => result.isEarned), hasLength(101));
      expect(results.first.name, 'Logro histórico');
      expect(results.first.awardedAt, DateTime.utc(2026, 11, 29, 3));
      expect(results[100].name, isNull);
      final pending = results.where((result) => !result.isEarned).single;
      expect(pending.name, 'pending');
      expect(pending.description, 'Descripción de prueba');
    },
  );

  for (final (status, error) in [
    (401, UsersError.sessionExpired),
    (403, UsersError.forbidden),
    (null, UsersError.connection),
  ]) {
    test(
      'maps ${status ?? 'timeout'} and avoids the catalog after an award failure',
      () async {
        var requests = 0;
        final client = MockClient((_) async {
          requests++;
          if (status == null) throw TimeoutException('test timeout');
          return http.Response('{}', status);
        });
        addTearDown(client.close);
        final repository = FamilyGroupAchievementsRepository(
          families: _FamilyRepository(),
          sessions: TestSessions(),
          api: FamilyGroupAchievementsApi(client: client),
        );

        await expectLater(
          repository.getAchievements(familyGroup.key),
          throwsA(isA<UsersException>().having((e) => e.error, 'error', error)),
        );
        expect(requests, 1);
      },
    );
  }
}

http.Response _json(List<Map<String, Object>> rows) => http.Response.bytes(
  utf8.encode(jsonEncode(rows)),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object> _award(int index, String achievementId) => {
  'id': 'award-$index',
  'achievementId': achievementId,
  'scope': 'FAMILY',
  'awardedAt': '2026-11-29T03:00:00Z',
};

Map<String, Object> _definition(
  String id, {
  String? name,
  String scope = 'FAMILY',
  bool active = false,
}) => {
  'id': id,
  'name': name ?? id,
  'scope': scope,
  'active': active,
  'description': 'Descripción de prueba',
};

class _FamilyRepository implements FamilyRepository {
  Family? family;

  @override
  Future<Family?> getMyFamily() async => family;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
