import 'package:flutter/foundation.dart';

import '../application/get_community_goal_panel_use_case.dart';
import '../application/create_community_goal_use_case.dart';
import '../application/join_community_goal_use_case.dart';
import '../domain/community_goal_repository.dart';

class CommunityGoalViewModel extends ChangeNotifier {
  CommunityGoalViewModel({
    required this.communityId,
    required this.isTopicCommunity,
    required this.getPanel,
    required this.createGoal,
    required this.joinGoal,
  });

  final int communityId;
  final bool isTopicCommunity;
  final GetCommunityGoalPanelUseCase getPanel;
  final CreateCommunityGoalUseCase createGoal;
  final JoinCommunityGoalUseCase joinGoal;

  CommunityGoalPanel? panel;
  Object? error;
  bool loading = false;
  bool saving = false;
  bool expanded = false;
  CommunityGoalTopic topic = CommunityGoalTopic.water;
  int _generation = 0;
  bool _disposed = false;

  bool get busy => loading || saving;
  bool get canCreate =>
      isTopicCommunity &&
      panel?.goal == null &&
      panel?.canCreate == true &&
      panel?.otherGoalActive == false;
  bool get canJoin =>
      panel?.goal?.isActive == true &&
      panel?.joined == false &&
      panel?.otherGoalActive == false;

  Future<void> refresh() async {
    if (saving || _disposed) return;
    final generation = ++_generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await getPanel.execute(communityId);
      if (!_current(generation)) return;
      panel = result;
    } catch (failure) {
      if (!_current(generation)) return;
      panel = null;
      error = failure;
    } finally {
      if (_current(generation)) {
        loading = false;
        notifyListeners();
      }
    }
  }

  void toggleExpanded() {
    expanded = !expanded;
    notifyListeners();
  }

  void selectTopic(CommunityGoalTopic value) {
    if (busy) return;
    topic = value;
    notifyListeners();
  }

  void clearError() {
    if (busy) return;
    error = null;
    notifyListeners();
  }

  Future<bool> create() async {
    if (busy || !canCreate || _disposed) return false;
    return _mutate(() => createGoal.execute(communityId, topic));
  }

  Future<bool> join() async {
    if (busy || !canJoin || _disposed) return false;
    final goalId = panel!.goal!.id;
    return _mutate(() => joinGoal.execute(goalId));
  }

  Future<bool> _mutate(Future<void> Function() operation) async {
    final generation = ++_generation;
    saving = true;
    error = null;
    notifyListeners();
    var committed = false;
    try {
      await operation();
      committed = true;
      if (!_current(generation)) return true;
      expanded = true;
      final refreshed = await getPanel.execute(communityId);
      if (!_current(generation)) return committed;
      panel = refreshed;
    } catch (failure) {
      if (!_current(generation)) return committed;
      panel = null;
      error = failure;
    } finally {
      if (_current(generation)) {
        saving = false;
        notifyListeners();
      }
    }
    return committed;
  }

  bool _current(int generation) => !_disposed && generation == _generation;

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
