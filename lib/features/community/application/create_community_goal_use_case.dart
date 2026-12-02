import '../domain/community_goal_repository.dart';

class CreateCommunityGoalUseCase {
  const CreateCommunityGoalUseCase({required this.repository});
  final CommunityGoalRepository repository;
  Future<void> execute(int communityId, CommunityGoalTopic topic) =>
      repository.createGoal(communityId, topic);
}
