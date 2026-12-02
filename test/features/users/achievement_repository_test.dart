import 'dart:convert';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/family.dart';
import 'package:ecomind_parents/features/users/domain/family_member.dart';
import 'package:ecomind_parents/features/users/domain/family_role.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/infrastructure/achievement_repository_impl.dart';
import 'package:ecomind_parents/features/users/infrastructure/family_report_repository_impl.dart';
import 'package:ecomind_parents/features/users/infrastructure/local/weekly_quests_local_data_source.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/achievement_dto.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/gamification_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _catalog = '/api/v1/gamification/achievements';
const _awards = '/api/v1/gamification/me/achievements';
const _familyAwards = '/api/v1/gamification/families/9/achievements';
const _earnedId = 'b4612b72-2db5-4d01-9b79-1ca9ef081963';
const _pendingId = 'b674cc30-783d-4cb7-be11-1e5c2d1bdbc0';
const _archivedId = 'bfdbc127-6c90-4ab1-8df8-6e091297283c';
const _missingId = 'e2f1f0bd-d767-4ef7-8899-7d5b945abc41';
const _date = '2026-11-14T18:00:00Z';

void main() {
  late _Sessions sessions;
  late AchievementRepositoryImpl repository;

  setUp(() {
    sessions = _Sessions();
    repository = AchievementRepositoryImpl(
      gamificationApi: GamificationApi(),
      sessionRepository: sessions,
    );
  });

  test('parses achievement data and tolerates missing or blank text', () {
    final definition = AchievementDto.fromJson(_definition(_earnedId));
    expect(definition.id, _earnedId);
    expect(definition.name, 'Reto de prueba');
    expect(definition.description, 'Descripción de prueba');
    expect(definition.metric, 'COMPLETED_QUESTS');
    expect(definition.target, 1);
    expect(definition.scope, 'INDIVIDUAL');
    expect(definition.active, isTrue);

    final sparse = AchievementDto.fromJson({
      'id': _earnedId,
      'description': '  ',
      'active': false,
    });
    expect(sparse.name, isEmpty);
    expect(sparse.description, isNull);
    expect(sparse.metric, isNull);
    expect(sparse.target, isNull);
    expect(sparse.active, isFalse);
  });

  test(
    'classifies after both paginations and picks a stable owned award',
    () async {
      final catalogPages = <String?>[];
      final awardPages = <String?>[];
      await http.runWithClient(
        () async {
          final catalog = await repository.getAchievementCatalog();
          expect(awardPages, ['0', '1']);
          expect(catalogPages, ['0', '1', '2']);

          final earned = catalog.firstWhere(
            (entry) => entry.achievementId == _earnedId,
          );
          final pending = catalog.firstWhere(
            (entry) => entry.achievementId == _pendingId,
          );
          expect(earned.isEarned, isTrue);
          expect(earned.active, isFalse);
          expect(earned.awardId, 'award-a');
          expect(earned.awardedAt, DateTime.parse(_date));
          expect(pending.awardId, isNull);
          expect(pending.awardedAt, isNull);
          expect(
            catalog.any((entry) => entry.achievementId == _archivedId),
            isFalse,
          );
          expect(
            catalog.any((entry) => entry.achievementId == _missingId),
            isFalse,
          );
          expect(catalog.where((entry) => entry.isEarned), hasLength(1));

          final detail = await repository.getAchievementDetail(earned);
          expect(detail.achievementId, _earnedId);
          expect(detail.description, 'Definición actualizada');
          expect(detail.awardId, 'award-a');
          expect(detail.awardedAt, DateTime.parse(_date));

          final pendingDetail = await repository.getAchievementDetail(pending);
          expect(pendingDetail.isEarned, isFalse);
          expect(pendingDetail.awardId, isNull);
          expect(pendingDetail.awardedAt, isNull);
          expect(awardPages, ['0', '1']);
        },
        () => MockClient((request) async {
          expect(request.headers['authorization'], 'Bearer fixture');
          final page = request.url.queryParameters['page'];
          switch (request.url.path) {
            case _awards:
              expect(request.url.queryParameters['size'], '100');
              awardPages.add(page);
              if (page == '0') {
                return _jsonResponse([
                  _award('award-old', _earnedId, date: '2026-10-01T00:00:00Z'),
                  _award('award-z', _earnedId),
                  _award('wrong-account', _pendingId, accountId: 20),
                  _award('wrong-scope', _pendingId, scope: 'FAMILY'),
                  for (var index = 0; index < 96; index++)
                    _award('orphan-$index', _missingId),
                ]);
              }
              return _jsonResponse([_award('award-a', _earnedId)]);
            case _catalog:
              expect(request.url.queryParameters['scope'], 'INDIVIDUAL');
              expect(request.url.queryParameters['size'], '100');
              catalogPages.add(page);
              if (page == '0') {
                return _jsonResponse([
                  _definition(_pendingId),
                  _definition(_archivedId, active: false),
                  for (var index = 0; index < 98; index++)
                    _definition('inactive-$index', active: false),
                ]);
              }
              if (page == '1') {
                return _jsonResponse([
                  _definition(_earnedId, active: false),
                  for (var index = 0; index < 99; index++)
                    _definition('collective-$index', scope: 'FAMILY'),
                ]);
              }
              return _jsonResponse([]);
            case '$_catalog/$_earnedId':
              return _jsonResponse({
                ..._definition(_earnedId, active: false),
                'description': 'Definición actualizada',
              });
            case '$_catalog/$_pendingId':
              return _jsonResponse(_definition(_pendingId));
            default:
              fail('Unexpected request: ${request.url}');
          }
        }),
      );
    },
  );

  for (final path in [_awards, _catalog]) {
    test(
      'rejects partial catalog after a connection failure at $path',
      () async {
        await http.runWithClient(
          () => expectLater(
            repository.getAchievementCatalog(),
            throwsA(_usersError(UsersError.connection)),
          ),
          () => MockClient((request) async {
            if (request.url.path != path) return _jsonResponse([]);
            if (request.url.queryParameters['page'] == '1') {
              throw http.ClientException('offline');
            }
            return _jsonResponse([
              for (var index = 0; index < 100; index++)
                path == _awards
                    ? _award('award-$index', _earnedId)
                    : _definition('definition-$index'),
            ]);
          }),
        );
      },
    );
  }

  test(
    'maps a missing UUID separately from network failure or expired session',
    () async {
      const selected = Achievement(achievementId: _missingId, name: 'Prueba');
      for (final (status, error) in [
        (404, UsersError.notFound),
        (401, UsersError.sessionExpired),
        (null, UsersError.connection),
      ]) {
        await http.runWithClient(
          () => expectLater(
            repository.getAchievementDetail(selected),
            throwsA(_usersError(error)),
          ),
          () => MockClient((request) async {
            expect(request.url.path, '$_catalog/$_missingId');
            if (status == null) throw http.ClientException('offline');
            return _jsonResponse({
              'code': status == 404 ? 'ACHIEVEMENT_NOT_FOUND' : 'UNAUTHORIZED',
            }, status);
          }),
        );
      }
      await sessions.clearSession();
      await http.runWithClient(
        () => expectLater(
          repository.getAchievementCatalog(),
          throwsA(_usersError(UsersError.sessionExpired)),
        ),
        () => MockClient(
          (_) async => fail('A missing session must stop before HTTP'),
        ),
      );
    },
  );

  test(
    'profile includes medals and definitions beyond the first page',
    () async {
      final medals = await http.runWithClient(
        repository.getMyAchievements,
        () => MockClient((request) async {
          final page = request.url.queryParameters['page'];
          return switch (request.url.path) {
            _awards => _jsonResponse(
              page == '0'
                  ? [
                      for (var i = 0; i < 99; i++)
                        _award('other-$i', 'other-definition-$i', accountId: 9),
                      _award('my-medal', _earnedId),
                    ]
                  : [
                      _award('my-medal', _earnedId),
                      _award('later-medal', _archivedId),
                    ],
            ),
            _catalog => _jsonResponse(
              page == '0'
                  ? [
                      for (var i = 0; i < 100; i++)
                        _definition('other-definition-$i'),
                    ]
                  : [
                      _definition(_earnedId),
                      _definition(_archivedId, active: false),
                    ],
            ),
            _ => fail('Unexpected request: ${request.url}'),
          };
        }),
      );
      expect(medals.map((medal) => medal.awardId), ['my-medal', 'later-medal']);
      expect(medals.last.name, 'Reto de prueba');
    },
  );

  test(
    'profile and family report retain their API defaults and award payload',
    () async {
      final requests = <String>[];
      final now = DateTime.now().toUtc().toIso8601String();
      await http.runWithClient(
        () async {
          final medals = await repository.getMyAchievements();
          expect(medals.single.awardId, 'award-a');
          expect(medals.single.name, 'Reto de prueba');

          final report =
              await FamilyReportRepositoryImpl(
                questsDataSource: WeeklyQuestsLocalDataSource(),
                gamificationApi: GamificationApi(),
                sessionRepository: sessions,
              ).getWeeklyReport(
                const Family(
                  id: 9,
                  name: 'Familia de prueba',
                  commitment: '',
                  members: [
                    FamilyMember(
                      id: 1,
                      userId: 2,
                      name: 'Miembro de prueba',
                      role: FamilyRole.child,
                      socialRole: SocialRole.student,
                      isCurrentUser: false,
                    ),
                  ],
                ),
              );
          expect(report.achievementsEarned, 2);
          expect(requests, [_awards, _catalog, _familyAwards]);
        },
        () => MockClient((request) async {
          expect(request.url.queryParameters, {'page': '0', 'size': '100'});
          requests.add(request.url.path);
          return switch (request.url.path) {
            _awards => _jsonResponse([_award('award-a', _earnedId)]),
            _catalog => _jsonResponse([_definition(_earnedId)]),
            _familyAwards => _jsonResponse([
              for (final id in ['first-family-award', 'second-family-award'])
                _award(id, _earnedId, scope: 'FAMILY', accountId: 9, date: now),
              _award(
                'past-family-award',
                _earnedId,
                scope: 'FAMILY',
                accountId: 9,
                date: '2001-01-01T00:00:00Z',
              ),
            ]),
            _ => fail('Unexpected request: ${request.url}'),
          };
        }),
      );
    },
  );
}

Matcher _usersError(UsersError error) => isA<UsersException>().having(
  (exception) => exception.error,
  'error',
  error,
);

Map<String, Object> _definition(
  String id, {
  bool active = true,
  String scope = 'INDIVIDUAL',
}) => {
  'id': id,
  'name': 'Reto de prueba',
  'description': 'Descripción de prueba',
  'metric': 'COMPLETED_QUESTS',
  'target': 1,
  'active': active,
  'scope': scope,
};

Map<String, Object> _award(
  String id,
  String achievementId, {
  String scope = 'INDIVIDUAL',
  int accountId = 8,
  String date = _date,
}) => {
  'id': id,
  'achievementId': achievementId,
  'scope': scope,
  'beneficiaryId': accountId,
  'awardedAt': date,
};

http.Response _jsonResponse(Object value, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(value)), status);

class _Sessions implements SessionRepository {
  Session? _session = Session(
    accessToken: 'fixture',
    accountId: 8,
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  );

  @override
  Future<Session?> getSession() async => _session;

  @override
  Future<void> clearSession() async => _session = null;

  @override
  Future<void> saveSession(Session session) async => _session = session;
}
