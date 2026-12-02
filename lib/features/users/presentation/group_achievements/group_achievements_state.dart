import '../../domain/group_achievements/group_achievement.dart';
import '../../domain/users_exception.dart';

class GroupAchievementsState {
  const GroupAchievementsState({
    this.groups = const [],
    this.selectedGroup,
    this.achievements = const [],
    this.isLoading = false,
    this.error,
  });

  final List<AchievementGroup> groups;
  final AchievementGroup? selectedGroup;
  final List<GroupAchievement> achievements;
  final bool isLoading;
  final UsersError? error;
}
