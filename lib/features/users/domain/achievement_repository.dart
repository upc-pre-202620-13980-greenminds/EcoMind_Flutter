import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/my_achievement.dart';

abstract class AchievementRepository {
  Future<List<MyAchievement>> getMyAchievements();
  Future<List<Achievement>> getAchievementCatalog();
  Future<Achievement> getAchievementDetail(Achievement selected);
}
