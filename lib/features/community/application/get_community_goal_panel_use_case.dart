import '../domain/community_goal_repository.dart';

class GetCommunityGoalPanelUseCase {
  const GetCommunityGoalPanelUseCase({required this.repository});
  final CommunityGoalRepository repository;
  Future<CommunityGoalPanel> execute(int communityId) =>
      repository.getGoalPanel(communityId);
}
