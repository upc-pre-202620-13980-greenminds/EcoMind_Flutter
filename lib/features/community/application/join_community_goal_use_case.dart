import '../domain/community_goal_repository.dart';

class JoinCommunityGoalUseCase {
  const JoinCommunityGoalUseCase({required this.repository});
  final CommunityGoalRepository repository;
  Future<void> execute(int goalId) => repository.joinGoal(goalId);
}
