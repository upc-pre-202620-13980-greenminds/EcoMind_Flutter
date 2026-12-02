import 'dart:async';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/quest_filters.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('quest metadata shares concurrent reads and explicit refresh requests new data', () async {
    final repository = QuestRepository(sessionRepository: _SessionRepository());
    final started = Completer<void>();
    final release = Completer<void>();
    var calls = 0;
    await http.runWithClient(
      () async {
        final first = repository.getQuest(1);
        final second = repository.getQuest(1);
        await started.future;
        expect(calls, 1);
        release.complete();
        await Future.wait([first, second]);
        await repository.getQuest(1);
        expect(calls, 1);
        repository.invalidateCatalog();
        await repository.getQuest(1);
        expect(calls, 2);
      },
      () => MockClient((request) async {
        calls++;
        if (!started.isCompleted) started.complete();
        await release.future;
        return http.Response(
          '{"id":1,"title":"Agua","description":"Revisar","theme":"CHECKBOX","type":"ACTIVITIES"}',
          200,
        );
      }),
    );
  });

  test('family search explicitly requests FAMILY and never reuses a general search response', () async {
    final repository = QuestRepository(sessionRepository: _SessionRepository());
    final requestedTypes = <String?>[];
    await http.runWithClient(
      () async {
        expect((await repository.search('agua')).single.id, 1);
        expect((await repository.searchFamily(' agua ')).single.id, 2);
        expect((await repository.searchFamily('agua')).single.id, 2);
        expect((await repository.search('agua')).single.id, 1);
        expect(requestedTypes, [null, 'FAMILY', null]);
      },
      () => MockClient((request) async {
        final type = request.url.queryParameters['questType'];
        requestedTypes.add(type);
        expect(request.url.queryParameters['title'], 'agua');
        // The backend intentionally omits family quests without the explicit type.
        return http.Response(
          type == 'FAMILY'
              ? '[{"id":2,"title":"Agua en familia","description":"Cerrar caños","theme":"CHECKBOX","type":"FAMILY"}]'
              : '[{"id":1,"title":"Agua","description":"Cerrar caños","theme":"CHECKBOX","type":"ACTIVITIES"}]',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
  });

  test('general search excludes family quests and filters the title response locally', () async {
    final paths = <String>[];
    final repository = QuestRepository(sessionRepository: _SessionRepository());
    await http.runWithClient(
      () async {
        final all = await repository.search('agua');
        final activities = await repository.search(
          'agua',
          filters: const QuestFilters(types: {'ACTIVITIES'}),
        );
        final family = await repository.search(
          'agua',
          filters: const QuestFilters(types: {'FAMILY'}),
        );
        expect(activities.single.id, 1);
        expect(all.single.id, 1);
        expect(family, isEmpty);
        expect(paths, ['/api/v1/quests/search']);
      },
      () => MockClient((request) async {
        paths.add(request.url.path);
        return http.Response(
          '[{"id":1,"title":"Agua","description":"Revisa los caños",'
          '"theme":"CHECKBOX","type":"ACTIVITIES"},'
          '{"id":2,"title":"Agua en casa","description":"Revisen los caños",'
          '"theme":"CHECKBOX","type":"FAMILY"}]',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
  });
}

class _SessionRepository implements SessionRepository {
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'test',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
    accountId: 1,
  );

  @override
  Future<void> saveSession(Session session) async {}

  @override
  Future<void> clearSession() async {}
}
