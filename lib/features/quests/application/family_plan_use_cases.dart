import '../domain/family_plan.dart';
import '../domain/quest.dart';
import '../domain/family_plan_repository.dart';

class FamilyPlanUseCases {
  const FamilyPlanUseCases({required this.repository});
  final FamilyPlanRepository repository;
  void invalidateViews() => repository.invalidateViews();
  Future<FamilyPlanDetails?> previousDetails(int planId) =>
      repository.previousDetails(planId);
  Future<FamilyPlanOverview?> previousOverview() =>
      repository.previousOverview();
  Future<FamilyPlanOverview> loadOverview({bool refresh = false}) =>
      repository.loadOverview(refresh: refresh);
  Future<FamilyPlanDetails> loadDetails(int planId, {bool refresh = false}) =>
      repository.loadDetails(planId, refresh: refresh);
  Future<FamilyPlanExecution> loadExecution(
    int planId,
    int itemId, {
    bool refresh = false,
  }) => repository.loadExecution(planId, itemId, refresh: refresh);
  void rememberDetails(FamilyPlanDetails details) =>
      repository.rememberDetails(details);
  Future<PlanMembership?> membership() => repository.membership();
  Future<FamilyPlanOverview> overview() => repository.overview();
  Future<FamilyPlan?> active(int familyId) => repository.active(familyId);
  Future<FamilyPlanDetails> details(int planId) => repository.details(planId);
  Future<FamilyPlan> ensureDraft() => repository.ensureDraft();
  Future<List<Quest>> search(String title) => repository.search(title);
  Future<FamilyPlan> update(
    int planId,
    List<int> questIds, {
    FamilyPlanDetails? knownDraft,
  }) => repository.update(planId, questIds, knownDraft: knownDraft);
  Future<FamilyPlan> activate(int planId) => repository.activate(planId);
  Future<FamilyPlan> complete(int planId) => repository.complete(planId);
  Future<void> delete(int planId) => repository.delete(planId);
  Future<FamilyPlanExecution> execution(
    int planId,
    int itemId, {
    QuestAssignment? knownAssignment,
  }) => repository.execution(planId, itemId, knownAssignment: knownAssignment);
  Future<FamilyPlanExecution> check(
    int planId,
    int itemId,
    int activityId,
    bool checked, {
    FamilyPlanExecution? knownExecution,
  }) => repository.check(
    planId,
    itemId,
    activityId,
    checked,
    knownExecution: knownExecution,
  );
}
