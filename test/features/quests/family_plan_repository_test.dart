import 'dart:convert';

import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/infrastructure/family_plan_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'family_plan_fakes.dart';

Map<String, Object?> planJson({
  String status = 'DRAFT',
  List<int> ids = const [10],
  int owner = 1,
  double progress = 0,
}) => {
  'id': 8,
  'familyId': 5,
  'ownerUserId': owner,
  'status': status,
  'progress': progress,
  'items': [
    for (final id in ids)
      {
        'id': id + 100,
        'questId': id,
        'progress': progress,
        'collaborativeSessionId': status == 'DRAFT' ? null : id + 1000,
      },
  ],
};
http.Response jsonResponse(Object? value, [int status = 200]) => http.Response(
  jsonEncode(value),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  late QuestRepository quests;
  late FamilyPlanRepository repository;
  setUp(() {
    quests = QuestRepository(sessionRepository: PlanTestSessions());
    repository = quests.familyPlans;
  });

  test('navigation snapshots are account scoped and a forced refresh bypasses them', () async {
    final sessions = PlanTestSessions();
    final plans = QuestRepository(sessionRepository: sessions).familyPlans;
    var requests = 0;
    await http.runWithClient(
      () async {
        expect((await plans.loadOverview()).membership?.userId, 1);
        await plans.loadOverview();
        expect(requests, 2);
        sessions.accountId = 2;
        expect((await plans.loadOverview()).membership?.userId, 2);
        expect(requests, 4);
        await plans.loadOverview(refresh: true);
        expect(requests, 6);
      },
      () => MockClient((request) async {
        requests++;
        if (request.url.path.endsWith('/family_user')) {
          return jsonResponse([
            {
              'id': 1,
              'userId': sessions.accountId,
              'familyId': 5,
              'familyRole': 'PARENT',
            },
          ]);
        }
        return jsonResponse([planJson(owner: sessions.accountId)]);
      }),
    );
  });

  test('saving a selection invalidates an older overview snapshot', () async {
    var serverPlan = planJson(ids: []);
    var listReads = 0;
    await http.runWithClient(
      () async {
        expect((await repository.loadOverview()).plans.single.items, isEmpty);
        await repository.update(
          8,
          [10],
          knownDraft: FamilyPlanDetails(
            plan: FamilyPlan.fromJson(serverPlan),
            membership: const PlanMembership(
              familyId: 5,
              userId: 1,
              role: 'PARENT',
            ),
            quests: const {},
          ),
        );
        expect(
          (await repository.loadOverview()).plans.single.items.single.questId,
          10,
        );
        expect(listReads, 2);
      },
      () => MockClient((request) async {
        if (request.url.path.endsWith('/family_user')) {
          return jsonResponse([
            {'id': 1, 'userId': 1, 'familyId': 5, 'familyRole': 'PARENT'},
          ]);
        }
        if (request.method == 'PUT') {
          serverPlan = planJson();
          return jsonResponse(serverPlan);
        }
        listReads++;
        return jsonResponse([serverPlan]);
      }),
    );
  });

  test(
    'saving a known draft makes a single PUT without reloading the plan',
    () async {
      final draft = FamilyPlanDetails(
        plan: FamilyPlan.fromJson(planJson(ids: [])),
        membership: const PlanMembership(
          familyId: 5,
          userId: 1,
          role: 'PARENT',
        ),
        quests: const {},
      );
      var requests = 0;
      await http.runWithClient(
        () async {
          await repository.update(8, [10, 11], knownDraft: draft);
          expect(requests, 1);
        },
        () => MockClient((request) async {
          requests++;
          expect(request.method, 'PUT');
          expect(request.url.path, '/api/v1/family-plans/8');
          return jsonResponse(planJson(ids: [10, 11]));
        }),
      );
    },
  );

  Future<void> serve(
    Future<void> Function() action, {
    String role = 'PARENT',
    Map<String, Object?>? plan,
    Future<http.Response> Function(http.Request)? handle,
  }) => http.runWithClient(
    action,
    () => MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer test');
      if (request.url.path.endsWith('/family_user')) {
        return jsonResponse([
          {'id': 1, 'userId': 1, 'familyId': 5, 'familyRole': role},
        ]);
      }
      if (request.url.path.endsWith('/quests/10')) {
        return jsonResponse({
          'id': 10,
          'title': 'Agua',
          'description': 'Cerrar caños',
          'theme': 'CHECKBOX',
          'type': 'FAMILY',
        });
      }
      if (request.url.path.endsWith('/family-plans/8') &&
          request.method == 'GET') {
        return jsonResponse(plan ?? planJson());
      }
      if (handle != null) return handle(request);
      throw StateError(
        'Unexpected request ${request.method} ${request.url.path}',
      );
    }),
  );

  test(
    'an existing owned draft is reused without creating another plan',
    () async {
      await serve(
        () async {
          expect((await repository.ensureDraft()).id, 8);
        },
        handle: (request) async {
          expect(request.method, 'GET');
          expect(request.url.queryParameters['familyId'], '5');
          return jsonResponse([planJson(owner: 2), planJson()]);
        },
      );
    },
  );
  test('creating a draft sends family ID and empty ordered items', () async {
    await serve(
      () async {
        expect((await repository.ensureDraft()).status, 'DRAFT');
      },
      handle: (request) async {
        if (request.method == 'GET') return jsonResponse([]);
        expect(request.method, 'POST');
        expect(jsonDecode(request.body), {'familyId': 5, 'items': []});
        return jsonResponse(planJson(ids: []), 201);
      },
    );
  });
  test('selection updates retain order and remove duplicates', () async {
    await serve(
      () async {
        await repository.update(8, [11, 10, 11]);
      },
      handle: (request) async {
        expect(request.method, 'PUT');
        expect(jsonDecode(request.body), {
          'items': [
            {'questId': 11},
            {'questId': 10},
          ],
        });
        return jsonResponse(planJson(ids: [11, 10]));
      },
    );
  });
  test('children and other parents cannot edit the owner draft', () async {
    await serve(
      () => expectLater(
        repository.update(8, [10]),
        throwsA(isA<FamilyPlanRule>()),
      ),
      role: 'CHILD',
    );
    await serve(
      () => expectLater(
        repository.update(8, [10]),
        throwsA(isA<FamilyPlanRule>()),
      ),
      plan: planJson(owner: 2),
    );
  });
  test('an empty draft cannot be activated', () async {
    await serve(
      () => expectLater(repository.activate(8), throwsA(isA<FamilyPlanRule>())),
      plan: planJson(ids: []),
    );
  });
  test(
    'active plans cannot be edited and completed plans cannot be deleted',
    () async {
      await serve(
        () => expectLater(
          repository.update(8, []),
          throwsA(isA<FamilyPlanRule>()),
        ),
        plan: planJson(status: 'ACTIVE'),
      );
      await serve(
        () => expectLater(repository.delete(8), throwsA(isA<FamilyPlanRule>())),
        plan: planJson(status: 'COMPLETED'),
      );
    },
  );
  test(
    'activation, completion and deletion use the Android endpoint contracts',
    () async {
      await serve(
        () async {
          expect((await repository.activate(8)).status, 'ACTIVE');
        },
        handle: (r) async {
          expect(r.method, 'POST');
          expect(r.url.path.endsWith('/activate'), isTrue);
          return jsonResponse(planJson(status: 'ACTIVE'));
        },
      );
      await serve(
        () async {
          expect((await repository.complete(8)).status, 'COMPLETED');
        },
        plan: planJson(status: 'ACTIVE', progress: 100),
        handle: (r) async {
          expect(r.url.path.endsWith('/complete'), isTrue);
          return jsonResponse(planJson(status: 'COMPLETED', progress: 100));
        },
      );
      await serve(
        () => repository.delete(8),
        handle: (r) async {
          expect(r.method, 'DELETE');
          return http.Response('', 204);
        },
      );
    },
  );
  test('no active plan is a valid empty state', () async {
    await serve(() async {
      expect(await repository.active(5), isNull);
    }, handle: (_) async => http.Response('', 404));
  });
  test('completion needs all item progress as well as overall progress', () {
    final plan = FamilyPlan.fromJson({
      ...planJson(status: 'ACTIVE', progress: 100),
      'items': [
        {'id': 110, 'questId': 10, 'progress': 20},
      ],
    });
    expect(plan.readyToComplete, isFalse);
  });

  test('family execution selects the assignment of its session, not another attempt', () async {
    await serve(
      () async {
        final execution = await repository.execution(8, 110);
        expect(execution.activities.assignment?.id, 300);
        expect(execution.canCheck, isTrue);
      },
      plan: planJson(status: 'ACTIVE'),
      handle: (request) async {
        final path = request.url.path;
        if (path.contains('/quest-users/me/status/')) {
          return jsonResponse(
            path.endsWith('/IN_PROGRESS')
                ? [
                    {
                      'id': 299,
                      'questId': 10,
                      'status': 'IN_PROGRESS',
                      'collaborativeSessionId': 999,
                    },
                    {
                      'id': 300,
                      'questId': 10,
                      'status': 'IN_PROGRESS',
                      'collaborativeSessionId': 1010,
                    },
                  ]
                : [],
          );
        }
        if (path.contains('/activities/quest/')) {
          return jsonResponse([
            {
              'id': 7,
              'order': 1,
              'description': 'Cerrar caño',
              'type': 'CHECKBOX',
            },
          ]);
        }
        if (path.endsWith('/activity-users/quest-user/300')) {
          return jsonResponse([
            {
              'id': 400,
              'activityId': 7,
              'questUserId': 300,
              'collaborativeSessionId': 1010,
              'progress': 0,
            },
          ]);
        }
        throw StateError('Unexpected request $path');
      },
    );
  });
  test('activities belonging to a different session are rejected', () async {
    await http.runWithClient(
      () async {
        await expectLater(
          quests.getDetails(
            FakeFamilyPlans.catalog.first,
            knownAssignment: constAssignment,
            expectedSessionId: 1010,
          ),
          throwsStateError,
        );
      },
      () => MockClient(
        (request) async => jsonResponse(
          request.url.path.contains('/activities/quest/')
              ? [
                  {
                    'id': 7,
                    'order': 1,
                    'description': 'Cerrar caño',
                    'type': 'CHECKBOX',
                  },
                ]
              : [
                  {
                    'id': 400,
                    'activityId': 7,
                    'questUserId': 300,
                    'collaborativeSessionId': 999,
                    'progress': 0,
                  },
                ],
        ),
      ),
    );
  });
}

const constAssignment = QuestAssignment(
  id: 300,
  questId: 10,
  status: 'IN_PROGRESS',
  collaborativeSessionId: 1010,
);
