import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/achievement_repository.dart';

class GetAchievementCatalogUseCase {
  final AchievementRepository repository;

  const new({required this.repository});

  Future<List<Achievement>> execute() => repository.getAchievementCatalog();
}
