import '../domain/family_plan.dart';
import 'quest_feature_view_model.dart';

import 'package:flutter/foundation.dart';

import '../application/get_quest_progress_use_case.dart';
import 'quest_load_state.dart';

class QuestProgressViewModel extends ChangeNotifier {
  QuestProgressViewModel({required this.getProgress, this.feature});
  final QuestFeatureViewModel? feature;
  QuestLoadState<FamilyPlanOverview> _plans = const QuestLoadState();
  int _plansVersion = 0;
  QuestLoadState<FamilyPlanOverview> get plans => _plans;
  Future<void> _loadPlans(bool force) async {
    final version = ++_plansVersion;
    _plans = _plans.loading();
    try {
      final value = await feature!.familyPlans.loadOverview(refresh: force);
      if (_disposed || version != _plansVersion) return;
      _plans = QuestLoadState(data: value);
    } catch (error) {
      if (_disposed || version != _plansVersion) return;
      _plans = QuestLoadState(data: _plans.data, error: questErrorFor(error));
    }
    if (!_disposed) notifyListeners();
  }

  final GetQuestProgressUseCase getProgress;
  QuestLoadState<QuestProgressOverview> _state = const QuestLoadState();
  QuestLoadState<QuestProgressOverview> get state => _state;
  bool _disposed = false;
  int _version = 0;
  Future<void> load({bool force = false}) async {
    if (_disposed) return;
    if (force) feature?.invalidateCatalog();
    final plans = feature == null ? Future<void>.value() : _loadPlans(force);
    final version = ++_version;
    _state = _state.loading();
    if (!_disposed) notifyListeners();
    QuestLoadState<QuestProgressOverview> next;
    try {
      next = QuestLoadState(data: await getProgress.execute());
    } catch (error) {
      next = QuestLoadState(data: _state.data, error: questErrorFor(error));
    }
    if (_disposed || version != _version) return;
    _state = next;
    notifyListeners();
    await plans;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
