import '../../domain/group_achievements/group_achievement.dart';
import '../../domain/group_achievements/group_achievements_repository.dart';

class GroupAchievementsUseCases {
  const GroupAchievementsUseCases({required this.repository});

  final GroupAchievementsRepository repository;

  Future<List<AchievementGroup>> getMyGroups() => repository.getMyGroups();

  Future<List<GroupAchievement>> getAchievements(AchievementGroupKey group) =>
      repository.getAchievements(group);
}
