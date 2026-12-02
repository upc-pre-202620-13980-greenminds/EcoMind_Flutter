import '../domain/community_goal_repository.dart';

class GetCommunityGoalPanelUseCase {
  const GetCommunityGoalPanelUseCase(this.repository);
  final CommunityGoalRepository repository;
  Future<CommunityGoalPanel> call(int communityId) =>
      repository.getGoalPanel(communityId);
}

class CreateCommunityGoalUseCase {
  const CreateCommunityGoalUseCase(this.repository);
  final CommunityGoalRepository repository;
  Future<void> call(int communityId, CommunityGoalTopic topic) =>
      repository.createGoal(communityId, topic);
}

class JoinCommunityGoalUseCase {
  const JoinCommunityGoalUseCase(this.repository);
  final CommunityGoalRepository repository;
  Future<void> call(int goalId) => repository.joinGoal(goalId);
}
