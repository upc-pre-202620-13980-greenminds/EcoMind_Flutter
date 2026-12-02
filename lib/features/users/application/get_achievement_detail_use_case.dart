import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/achievement_repository.dart';

class GetAchievementDetailUseCase {
  final AchievementRepository repository;

  const new({required this.repository});

  Future<Achievement> execute(Achievement selected) =>
      repository.getAchievementDetail(selected);
}
