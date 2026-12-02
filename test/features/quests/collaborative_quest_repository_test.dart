import 'dart:convert';

import 'package:ecomind_parents/features/quests/domain/quest_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/collaborative_quest_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('an empty party needs no membership scan', () async {
    final repository = CollaborativeQuestRepository(
      sessionRepository: TestSessions(),
    );
    var requests = 0;
    await http.runWithClient(
      () async {
        final party = await repository.state(4);
        expect(party.sessionId, isNull);
        expect(requests, 1);
      },
      () => MockClient((_) async {
        requests++;
        return _json({...partyJson(enrolled: false), 'session': null});
      }),
    );
  });

  test('repeated profile loads reuse cached names and avatars', () async {
    final repository = CollaborativeQuestRepository(
      sessionRepository: TestSessions(),
    );
    var requests = 0;
    await http.runWithClient(
      () async {
        await repository.people({2});
        final people = await repository.people({2});
        expect(people[2]?.name, 'Ana');
        expect(requests, 1);
      },
      () => MockClient((_) async {
        requests++;
        return _json({'name': 'Ana', 'avatarImageReference': 'avatar_leaf'});
      }),
    );
  });

  late CollaborativeQuestRepository repository;
  setUp(
    () => repository = CollaborativeQuestRepository(
      sessionRepository: TestSessions(),
    ),
  );

  test('membership operations use Android contracts, including empty 204 responses', () async {
    final calls = <String>[];
    await http.runWithClient(
      () async {
        await repository.create(4);
        await repository.invite(10, 2);
        await repository.accept(21);
        await repository.decline(22);
        await repository.start(10);
        await repository.leave(21);
        await repository.remove(22);
        await repository.cancel(10);
      },
      () => MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer test');
        calls.add('${request.method} ${request.url.path}');
        if (request.url.path == '/api/v1/collaborative-quests') {
          expect(jsonDecode(request.body), {'questId': 4});
        }
        if (request.url.path == '/api/v1/collaborative-quest-members') {
          expect(jsonDecode(request.body), {
            'sessionId': 10,
            'invitedUserId': 2,
          });
        }
        return http.Response('', 204);
      }),
    );
    expect(calls, [
      'POST /api/v1/collaborative-quests',
      'POST /api/v1/collaborative-quest-members',
      'PATCH /api/v1/collaborative-quest-members/21/accept',
      'PATCH /api/v1/collaborative-quest-members/22/decline',
      'POST /api/v1/collaborative-quests/10/start',
      'PATCH /api/v1/collaborative-quest-members/21/leave',
      'PATCH /api/v1/collaborative-quest-members/22/remove',
      'DELETE /api/v1/collaborative-quests/10',
    ]);
  });

  test('an accepted session takes precedence over a pending invitation for the same quest', () async {
    await http.runWithClient(
      () async {
        final state = await repository.state(4);
        expect(state.sessionId, 10);
        expect(state.isEnrolled, isTrue);
        expect(state.isOwner, isTrue);
        expect(state.allows('canStart'), isTrue);
      },
      () => MockClient((request) async {
        if (request.url.path.endsWith('/me')) {
          expect(request.url.queryParameters, {'status': 'ACCEPTED'});
          return _json([
            {'sessionId': 10},
          ]);
        }
        if (request.url.path.endsWith('/10/state')) {
          return _json(partyJson());
        }
        expect(request.url.queryParameters, {'questId': '4'});
        return _json(partyJson(enrolled: false));
      }),
    );
  });

  test('only accepted friendships belonging to the account can be invited, with profile fallback', () async {
    await http.runWithClient(
      () async {
        final friends = await repository.friends();
        expect(friends.map((f) => f.id).toSet(), {2, 3});
        expect(friends.firstWhere((f) => f.id == 3).name, isNull);
      },
      () => MockClient((request) async {
        if (request.url.path.endsWith('/friend')) {
          expect(request.url.queryParameters, {'user_id': '1'});
          return _json([
            {'requesterId': 1, 'receiverId': 2, 'status': 'ACCEPTED'},
            {'requesterId': 2, 'receiverId': 1, 'status': 'ACCEPTED'},
            {'requesterId': 3, 'receiverId': 1, 'status': 'ACCEPTED'},
            {'requesterId': 1, 'receiverId': 4, 'status': 'PENDING'},
            {'requesterId': 5, 'receiverId': 6, 'status': 'ACCEPTED'},
          ]);
        }
        if (request.url.path.endsWith('/2')) {
          return _json({'name': 'Ana', 'avatarImageReference': 'avatar_leaf'});
        }
        return http.Response('', 404);
      }),
    );
  });

  test(
    'backend failures remain failures rather than successful mutations',
    () async {
      await http.runWithClient(
        () async {
          await expectLater(
            repository.accept(21),
            throwsA(
              isA<QuestException>().having(
                (e) => e.error,
                'error',
                QuestError.conflict,
              ),
            ),
          );
        },
        () => MockClient(
          (_) async => http.Response(
            '{"code":"CONFLICT","message":"Active quest"}',
            409,
          ),
        ),
      );
    },
  );

  test('expired sessions fail before making requests', () async {
    final expired = CollaborativeQuestRepository(
      sessionRepository: TestSessions(expired: true),
    );
    await http.runWithClient(
      () async {
        await expectLater(
          expired.invitations(),
          throwsA(
            isA<QuestException>().having(
              (e) => e.error,
              'error',
              QuestError.sessionExpired,
            ),
          ),
        );
      },
      () => MockClient((_) async => throw StateError('Must not call network')),
    );
  });
}

http.Response _json(Object value) => http.Response(
  jsonEncode(value),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> partyJson({
  bool enrolled = true,
  bool owner = true,
  bool started = false,
}) {
  final member = {
    'id': 20,
    'userId': 1,
    'status': 'ACCEPTED',
    'role': owner ? 'OWNER' : 'MEMBER',
  };
  return {
    'session': {
      'id': 10,
      'questId': 4,
      'status': started ? 'STARTED' : 'PENDING',
    },
    'members': enrolled
        ? [
            member,
            {'id': 21, 'userId': 2, 'role': 'MEMBER', 'status': 'PENDING'},
          ]
        : [],
    'currentMember': enrolled ? member : null,
    'permissions': {
      'canInvite': enrolled && owner && !started,
      'canStart': enrolled && owner && !started,
      'canLeave': enrolled && (!owner || started),
      'canRemoveMembers': owner && !started,
      'canDeleteSession': enrolled && owner && !started,
    },
    'unavailableUserIds': [3],
  };
}

class TestSessions implements SessionRepository {
  TestSessions({this.expired = false});
  final bool expired;
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'test',
    accountId: 1,
    expiresAt: DateTime.now().add(Duration(hours: expired ? -1 : 1)),
  );
  @override
  Future<void> saveSession(Session session) async {}
  @override
  Future<void> clearSession() async {}
}
