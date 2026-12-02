import 'community.dart';

enum CommunityGoalTopic { water, energy, recycle }

class CommunityGoalPanel {
  const CommunityGoalPanel({
    required this.goal,
    required this.canCreate,
    required this.joined,
    required this.otherGoalActive,
    required this.memberCount,
    required this.targetPreview,
  });

  final CommunityGoal? goal;
  final bool canCreate;
  final bool joined;
  final bool otherGoalActive;
  final int memberCount;
  final int targetPreview;
}

abstract class CommunityGoalRepository {
  Future<CommunityGoalPanel> getGoalPanel(int communityId);
  Future<void> createGoal(int communityId, CommunityGoalTopic topic);
  Future<void> joinGoal(int goalId);
}
