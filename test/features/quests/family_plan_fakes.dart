import 'dart:async';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/infrastructure/family_plan_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository.dart';

class PlanTestSessions implements SessionRepository {
  PlanTestSessions({this.accountId = 1});
  int accountId;
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'test',
    accountId: accountId,
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  );
  @override
  Future<void> saveSession(Session session) async {}
  @override
  Future<void> clearSession() async {}
}

class PlanTestQuests extends QuestRepository {
  PlanTestQuests() : super(sessionRepository: PlanTestSessions());
  late final FakeFamilyPlans _plans = FakeFamilyPlans(this);
  @override
  FakeFamilyPlans get familyPlans => _plans;
  int individualCompletions = 0;
  @override
  Future<void> finish(int assignmentId) async {
    individualCompletions++;
  }
}

class FakeFamilyPlans extends FamilyPlanRepository {
  FakeFamilyPlans(QuestRepository quests)
    : super(sessions: PlanTestSessions(), quests: quests);
  static const catalog = [
    Quest(
      id: 10,
      title: 'Ahorrar agua',
      description: 'Cierra los caños en familia.',
      theme: 'CHECKBOX',
      type: 'FAMILY',
      category: 'WATER',
      minutes: 10,
    ),
    Quest(
      id: 11,
      title: 'Apagar luces',
      description: 'Apaga las luces que no usas.',
      theme: 'CHECKBOX',
      type: 'FAMILY',
      category: 'ENERGY',
      minutes: 20,
    ),
  ];
  PlanMembership? member = const PlanMembership(
    familyId: 5,
    userId: 1,
    role: 'PARENT',
  );
  FamilyPlan? plan;
  bool fail = false;
  int creations = 0;
  int checks = 0;
  int detailLoads = 0;
  int overviewLoads = 0;
  Completer<void>? detailsGate;
  bool deleted = false;
  bool completed = false;
  Completer<void>? updateGate;
  final writes = <List<int>>[];
  @override
  Future<FamilyPlanOverview> overview() async {
    overviewLoads++;
    if (fail) throw StateError('Unavailable');
    return FamilyPlanOverview(
      membership: member,
      plans: [if (plan != null && !deleted) plan!],
    );
  }

  @override
  Future<FamilyPlan> ensureDraft() async {
    if (member == null) throw const FamilyPlanRule('membership');
    if (!member!.isParent) throw const FamilyPlanRule('parent');
    if (plan == null) {
      creations++;
      plan = const FamilyPlan(id: 8, familyId: 5, ownerId: 1, status: 'DRAFT');
    }
    return plan!;
  }

  @override
  Future<FamilyPlanDetails> details(int planId) async {
    detailLoads++;
    await detailsGate?.future;
    if (fail) throw StateError('Unavailable');
    return FamilyPlanDetails(
      plan: plan!,
      membership: member!,
      quests: {for (final q in catalog) q.id: q},
    );
  }

  @override
  Future<List<Quest>> search(String title) async => catalog
      .where((q) => q.title.toLowerCase().contains(title.toLowerCase()))
      .toList();
  @override
  Future<FamilyPlan> update(
    int planId,
    List<int> ids, {
    FamilyPlanDetails? knownDraft,
  }) async {
    invalidateViews();
    writes.add(ids.toList());
    await updateGate?.future;
    if (fail) throw StateError('Unavailable');
    return plan = FamilyPlan(
      id: 8,
      familyId: 5,
      ownerId: 1,
      status: 'DRAFT',
      items: [
        for (final id in ids.toSet()) FamilyPlanItem(id: id + 100, questId: id),
      ],
    );
  }

  @override
  Future<FamilyPlan> activate(int planId) async {
    invalidateViews();
    return plan = FamilyPlan(
      id: 8,
      familyId: 5,
      ownerId: 1,
      status: 'ACTIVE',
      items: [
        for (final item in plan!.items)
          FamilyPlanItem(
            id: item.id,
            questId: item.questId,
            sessionId: item.id + 1000,
          ),
      ],
    );
  }

  @override
  Future<void> delete(int planId) async {
    invalidateViews();
    deleted = true;
  }

  @override
  Future<FamilyPlan> complete(int planId) async {
    invalidateViews();
    completed = true;
    return plan = FamilyPlan(
      id: 8,
      familyId: 5,
      ownerId: 1,
      status: 'COMPLETED',
      progress: 100,
      items: plan!.items,
    );
  }

  @override
  Future<FamilyPlanExecution> execution(
    int planId,
    int itemId, {
    QuestAssignment? knownAssignment,
    int? expectedSessionId,
  }) async {
    final d = await details(planId);
    final item = plan!.items.singleWhere((i) => i.id == itemId);
    return FamilyPlanExecution(
      details: d,
      item: item,
      quest: d.quests[item.questId]!,
      activities: (
        assignment: QuestAssignment(
          id: 300,
          questId: item.questId,
          status: item.progress >= 100 ? 'COMPLETED' : 'IN_PROGRESS',
          progress: item.progress,
          collaborativeSessionId: item.sessionId,
        ),
        activities: [
          QuestActivity(
            description: 'Cerrar el caño',
            type: 'CHECKBOX',
            assignmentId: 400,
            isComplete: item.progress >= 100,
            minCharacters: 1,
          ),
        ],
      ),
    );
  }

  @override
  Future<FamilyPlanExecution> check(
    int planId,
    int itemId,
    int activityId,
    bool checked, {
    FamilyPlanExecution? knownExecution,
  }) async {
    invalidateViews();
    checks++;
    final items = [
      for (final item in plan!.items)
        if (item.id == itemId)
          FamilyPlanItem(
            id: item.id,
            questId: item.questId,
            sessionId: item.sessionId,
            progress: checked ? 100 : 0,
          )
        else
          item,
    ];
    plan = FamilyPlan(
      id: 8,
      familyId: 5,
      ownerId: 1,
      status: 'ACTIVE',
      progress:
          items.fold<double>(0, (sum, i) => sum + i.progress) / items.length,
      items: items,
    );
    return execution(planId, itemId);
  }
}
