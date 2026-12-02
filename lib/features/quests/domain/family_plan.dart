import 'package:ecomind_parents/features/quests/domain/quest.dart';

class FamilyPlanItem {
  const FamilyPlanItem({
    required this.id,
    required this.questId,
    this.sessionId,
    this.progress = 0,
  });
  factory FamilyPlanItem.fromJson(Map<String, dynamic> json) => FamilyPlanItem(
    id: json['id'] as int,
    questId: json['questId'] as int,
    sessionId: json['collaborativeSessionId'] as int?,
    progress: (json['progress'] as num?)?.toDouble() ?? 0,
  );
  final int id;
  final int questId;
  final int? sessionId;
  final double progress;
}

class FamilyPlan {
  const FamilyPlan({
    required this.id,
    required this.familyId,
    required this.ownerId,
    required this.status,
    this.progress = 0,
    this.items = const [],
  });
  factory FamilyPlan.fromJson(Map<String, dynamic> json) => FamilyPlan(
    id: json['id'] as int,
    familyId: json['familyId'] as int,
    ownerId: json['ownerUserId'] as int,
    status: json['status'] as String,
    progress: (json['progress'] as num?)?.toDouble() ?? 0,
    items: (json['items'] as List? ?? [])
        .map((e) => FamilyPlanItem.fromJson(e))
        .toList(),
  );
  final int id;
  final int familyId;
  final int ownerId;
  final String status;
  final double progress;
  final List<FamilyPlanItem> items;
  int get completedItems => items.where((item) => item.progress >= 100).length;
  bool get readyToComplete =>
      status == 'ACTIVE' &&
      progress >= 100 &&
      items.isNotEmpty &&
      completedItems == items.length;
}

class PlanMembership {
  const PlanMembership({
    required this.familyId,
    required this.userId,
    required this.role,
  });
  final int familyId;
  final int userId;
  final String role;
  bool get isParent => role == 'PARENT';
}

class FamilyPlanOverview {
  const FamilyPlanOverview({this.membership, this.plans = const []});
  final PlanMembership? membership;
  final List<FamilyPlan> plans;
  FamilyPlan? get active =>
      plans.where((p) => p.status == 'ACTIVE').firstOrNull;
  FamilyPlan? get draft => plans
      .where((p) => p.status == 'DRAFT' && p.ownerId == membership?.userId)
      .firstOrNull;
}

class FamilyPlanDetails {
  const FamilyPlanDetails({
    required this.plan,
    required this.membership,
    required this.quests,
  });
  final FamilyPlan plan;
  final PlanMembership membership;
  final Map<int, Quest> quests;
  bool get canManage =>
      membership.isParent &&
      membership.userId == plan.ownerId &&
      membership.familyId == plan.familyId;
  bool get canEdit => canManage && plan.status == 'DRAFT';
  bool get canActivate => canEdit && plan.items.isNotEmpty;
  bool get canDelete =>
      canManage && const ['DRAFT', 'ACTIVE'].contains(plan.status);
  bool get canComplete => canManage && plan.readyToComplete;
}

class FamilyPlanExecution {
  const FamilyPlanExecution({
    required this.details,
    required this.item,
    required this.quest,
    required this.activities,
  });
  final FamilyPlanDetails details;
  final FamilyPlanItem item;
  final Quest quest;
  final QuestDetails activities;
  bool get canCheck =>
      details.plan.status == 'ACTIVE' &&
      activities.assignment?.isPending == true;
}
