import '../domain/community_repository.dart';
import '../domain/community_achievement.dart';

class GetCommunityAchievementsUseCase {
  const GetCommunityAchievementsUseCase({required this.repository});
  final CommunityRepository repository;
  Future<List<CommunityAchievement>> execute(int communityId) =>
      repository.getAchievements(communityId);
}
