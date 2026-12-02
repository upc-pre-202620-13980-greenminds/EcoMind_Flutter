import 'package:ecomind_parents/features/users/application/get_achievement_detail_use_case.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_load_view_model.dart';

class AchievementDetailViewModel extends AchievementLoadViewModel<Achievement> {
  final GetAchievementDetailUseCase getDetail;
  final Achievement selected;

  new({required this.getDetail, required this.selected});

  @override
  Future<Achievement> fetch() => getDetail.execute(selected);
}
