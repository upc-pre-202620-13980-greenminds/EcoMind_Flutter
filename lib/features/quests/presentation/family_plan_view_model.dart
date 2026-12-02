import 'package:flutter/foundation.dart';

import '../domain/family_plan.dart';
import '../domain/quest.dart';
import '../application/family_plan_use_cases.dart';
import 'quest_operation_state.dart';

class FamilyPlanViewModel extends ChangeNotifier {
  FamilyPlanViewModel({required this.useCases});
  final FamilyPlanUseCases useCases;
  int _pending = 0;
  bool _disposed = false;
  Object? _error;
  QuestOperationState get operationState =>
      QuestOperationState(isBusy: _pending > 0, error: _error);
  Future<T> _perform<T>(Future<T> Function() action) async {
    _pending++;
    _error = null;
    if (!_disposed) notifyListeners();
    try {
      return await action();
    } catch (error) {
      _error = error;
      rethrow;
    } finally {
      _pending--;
      if (!_disposed) notifyListeners();
    }
  }

  void invalidateViews() => useCases.invalidateViews();
  Future<FamilyPlanDetails?> previousDetails(int planId) =>
      _perform(() => useCases.previousDetails(planId));
  Future<FamilyPlanOverview?> previousOverview() =>
      _perform(() => useCases.previousOverview());
  Future<FamilyPlanOverview> loadOverview({bool refresh = false}) =>
      _perform(() => useCases.loadOverview(refresh: refresh));
  Future<FamilyPlanDetails> loadDetails(int planId, {bool refresh = false}) =>
      _perform(() => useCases.loadDetails(planId, refresh: refresh));
  Future<FamilyPlanExecution> loadExecution(
    int planId,
    int itemId, {
    bool refresh = false,
  }) =>
      _perform(() => useCases.loadExecution(planId, itemId, refresh: refresh));
  void rememberDetails(FamilyPlanDetails details) =>
      useCases.rememberDetails(details);
  Future<PlanMembership?> membership() => _perform(() => useCases.membership());
  Future<FamilyPlanOverview> overview() => _perform(() => useCases.overview());
  Future<FamilyPlan?> active(int familyId) =>
      _perform(() => useCases.active(familyId));
  Future<FamilyPlanDetails> details(int planId) =>
      _perform(() => useCases.details(planId));
  Future<FamilyPlan> ensureDraft() => _perform(() => useCases.ensureDraft());
  Future<List<Quest>> search(String title) =>
      _perform(() => useCases.search(title));
  Future<FamilyPlan> update(
    int planId,
    List<int> questIds, {
    FamilyPlanDetails? knownDraft,
  }) =>
      _perform(() => useCases.update(planId, questIds, knownDraft: knownDraft));
  Future<FamilyPlan> activate(int planId) =>
      _perform(() => useCases.activate(planId));
  Future<FamilyPlan> complete(int planId) =>
      _perform(() => useCases.complete(planId));
  Future<void> delete(int planId) => _perform(() => useCases.delete(planId));
  Future<FamilyPlanExecution> execution(
    int planId,
    int itemId, {
    QuestAssignment? knownAssignment,
  }) => _perform(
    () => useCases.execution(planId, itemId, knownAssignment: knownAssignment),
  );
  Future<FamilyPlanExecution> check(
    int planId,
    int itemId,
    int activityId,
    bool checked, {
    FamilyPlanExecution? knownExecution,
  }) => _perform(
    () => useCases.check(
      planId,
      itemId,
      activityId,
      checked,
      knownExecution: knownExecution,
    ),
  );
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
