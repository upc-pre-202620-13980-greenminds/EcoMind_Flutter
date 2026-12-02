import 'group_achievement.dart';

abstract class GroupAchievementsRepository {
  Future<List<AchievementGroup>> getMyGroups();
  Future<List<GroupAchievement>> getAchievements(AchievementGroupKey group);
}
