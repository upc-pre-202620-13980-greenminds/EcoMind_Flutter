import 'dart:convert';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest_exception.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository_impl.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quest_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quests_http_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'minigame_repository_test.dart' show TestSessions, jsonResponse;

const quest = Quest(
  id: 2,
  title: 'Agua',
  description: '',
  theme: 'CHECKBOX',
  type: 'ACTIVITIES',
);

QuestRepositoryImpl repository([TestSessions? sessions]) => QuestRepositoryImpl(
  api: QuestApi(client: QuestsHttpClient()),
  sessionRepository: sessions ?? TestSessions(),
);

void main() {
  test('progress initializes the daily quest, deduplicates assignments and retains unavailable quests', () async {
    var initialized = false;
    await http.runWithClient(
      () async {
        final entries = await repository().getProgress();
        expect(entries.map((e) => e.assignment.id), [3, 4, 5]);
        expect(entries.first.quest!.id, 2);
        expect(entries.last.quest, isNull);
      },
      () => MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/status/IN_PROGRESS')) {
          initialized = true;
          return jsonResponse([assignment(3, 'IN_PROGRESS')]);
        }
        if (path.endsWith('/status/READY_TO_COMPLETE')) {
          expect(initialized, isTrue);
          return jsonResponse([
            assignment(3, 'READY_TO_COMPLETE'),
            assignment(4, 'READY_TO_COMPLETE'),
          ]);
        }
        if (path.endsWith('/status/COMPLETED')) {
          expect(initialized, isTrue);
          return jsonResponse([
            {...assignment(5, 'COMPLETED'), 'questId': 99},
          ]);
        }
        if (path.endsWith('/quests/99')) return http.Response('{}', 404);
        expect(path, '/api/v1/quests');
        return jsonResponse([
          {'id': 2, 'title': 'Agua', 'description': '', 'type': 'ACTIVITIES'},
        ]);
      }),
    );
  });

  test('activity execution uses saved descriptions, configuration and assignment snapshots', () async {
    final paths = <String>[];
    await http.runWithClient(
      () async {
        final repo = repository();
        final details = await repo.getDetails(quest, assignmentId: 3);
        expect(details.assignment!.id, 3);
        final activity = details.activities.single;
        expect(activity.description, 'Pregunta guardada');
        expect(activity.minCharacters, 12);
        expect(activity.response, 'Respuesta guardada');
        final result = await repo.submit(7, {'text': 'Una respuesta nueva'});
        expect(result.assignment.status, 'READY_TO_COMPLETE');
        expect(result.isComplete, isTrue);
        expect(result.response, 'Una respuesta nueva');
        await repo.finish(3);
        expect(paths.where((p) => p.endsWith('/quest-users/3')).length, 2);
      },
      () => MockClient((request) async {
        final path = request.url.path;
        paths.add(path);
        if (path.endsWith('/activities/quest/2')) {
          return jsonResponse([
            {
              'id': 6,
              'order': 1,
              'description': 'Pregunta actualizada',
              'type': 'WRITE',
            },
          ]);
        }
        if (path.endsWith('/activity-users/quest-user/3')) {
          return jsonResponse([
            {
              'id': 7,
              'activityId': 6,
              'activityDescription': 'Pregunta guardada',
              'activityConfiguration': {'minCharacters': 12},
              'responseText': 'Respuesta guardada',
              'progress': 0,
            },
          ]);
        }
        if (path.endsWith('/activity-users/7/submit')) {
          expect(request.method, 'POST');
          expect(jsonDecode(request.body), {
            'data': {'text': 'Una respuesta nueva'},
          });
          return jsonResponse({
            'questUserId': 3,
            'progress': 100,
            'responseText': 'Una respuesta nueva',
          });
        }
        if (path.endsWith('/quest-users/3/complete')) {
          return http.Response('', 204);
        }
        expect(path, '/api/v1/quest-users/3');
        return jsonResponse(
          assignment(
            3,
            paths.any((p) => p.endsWith('/submit'))
                ? 'READY_TO_COMPLETE'
                : 'IN_PROGRESS',
          ),
        );
      }),
    );
  });

  test('a cached title search never leaks results between accounts', () async {
    final sessions = SwitchingSessions();
    final repo = repository(sessions);
    var requests = 0;
    await http.runWithClient(
      () async {
        expect((await repo.search('agua')).single.title, 'Account 1');
        await repo.search('agua');
        sessions.accountId = 2;
        expect((await repo.search('agua')).single.title, 'Account 2');
        expect(requests, 2);
      },
      () => MockClient((request) async {
        requests++;
        return jsonResponse([
          {
            'id': 2,
            'title': 'Account ${sessions.accountId}',
            'description': '',
            'type': 'ACTIVITIES',
          },
        ]);
      }),
    );
  });

  test(
    'repository translates API and transport failures to domain errors',
    () async {
      for (final (status, error) in [
        (401, QuestError.sessionExpired),
        (403, QuestError.forbidden),
        (404, QuestError.notFound),
        (409, QuestError.conflict),
        (422, QuestError.invalidState),
        (400, QuestError.invalidState),
        (410, QuestError.invalidState),
        (500, QuestError.connection),
        (503, QuestError.connection),
      ]) {
        await http.runWithClient(
          () => expectLater(
            repository().getCatalog(),
            throwsA(
              isA<QuestException>().having((e) => e.error, 'error', error),
            ),
          ),
          () => MockClient((_) async => http.Response('{}', status)),
        );
      }
      await http.runWithClient(
        () => expectLater(
          repository().getCatalog(),
          throwsA(
            isA<QuestException>().having(
              (e) => e.error,
              'error',
              QuestError.connection,
            ),
          ),
        ),
        () => MockClient(
          (_) async => throw http.ClientException('Connection lost'),
        ),
      );
    },
  );
}

Map<String, Object> assignment(int id, String status) => {
  'id': id,
  'questId': 2,
  'status': status,
  'progress': status == 'IN_PROGRESS' ? 0 : 100,
};

class SwitchingSessions extends TestSessions {
  int accountId = 1;
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'test-$accountId',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
    accountId: accountId,
  );
}
