import 'family_plan.dart';
import 'quest.dart';

abstract class FamilyPlanRepository {
  void invalidateViews();
  Future<FamilyPlanDetails?> previousDetails(int planId);
  Future<FamilyPlanOverview?> previousOverview();
  Future<FamilyPlanOverview> loadOverview({bool refresh = false});
  Future<FamilyPlanDetails> loadDetails(int planId, {bool refresh = false});
  Future<FamilyPlanExecution> loadExecution(
    int planId,
    int itemId, {
    bool refresh = false,
  });
  void rememberDetails(FamilyPlanDetails details);
  Future<PlanMembership?> membership();
  Future<FamilyPlanOverview> overview();
  Future<FamilyPlan?> active(int familyId);
  Future<FamilyPlanDetails> details(int planId);
  Future<FamilyPlan> ensureDraft();
  Future<List<Quest>> search(String title);
  Future<FamilyPlan> update(
    int planId,
    List<int> questIds, {
    FamilyPlanDetails? knownDraft,
  });
  Future<FamilyPlan> activate(int planId);
  Future<FamilyPlan> complete(int planId);
  Future<void> delete(int planId);
  Future<FamilyPlanExecution> execution(
    int planId,
    int itemId, {
    QuestAssignment? knownAssignment,
  });
  Future<FamilyPlanExecution> check(
    int planId,
    int itemId,
    int activityId,
    bool checked, {
    FamilyPlanExecution? knownExecution,
  });
}

class FamilyPlanRule implements Exception {
  const FamilyPlanRule(this.reason);
  final String reason;
}
