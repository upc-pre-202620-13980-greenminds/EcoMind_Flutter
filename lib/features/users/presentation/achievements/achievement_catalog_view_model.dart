import 'package:ecomind_parents/features/users/application/get_achievement_catalog_use_case.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_load_view_model.dart';

enum AchievementCategory { earned, pending }

class AchievementCatalogViewModel
    extends AchievementLoadViewModel<List<Achievement>> {
  final GetAchievementCatalogUseCase getCatalog;

  new({required this.getCatalog});

  AchievementCategory _category = AchievementCategory.earned;
  AchievementCategory get category => _category;

  void select(AchievementCategory category) {
    if (_category == category) return;
    _category = category;
    notifyListeners();
  }

  @override
  Future<List<Achievement>> fetch() => getCatalog.execute();
}
