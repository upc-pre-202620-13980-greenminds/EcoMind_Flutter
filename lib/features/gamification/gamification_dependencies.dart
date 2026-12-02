import 'package:http/http.dart' as http;
import 'package:ecomind_parents/core/app_database.dart';
import 'package:ecomind_parents/features/community/infrastructure/community_repository.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/application/group_achievements/group_achievements_use_cases.dart';
import 'package:ecomind_parents/features/users/domain/achievement_share.dart';
import 'package:ecomind_parents/features/users/domain/family_repository.dart';
import 'package:ecomind_parents/features/users/infrastructure/achievement_share_repository_impl.dart';
import 'package:ecomind_parents/features/users/infrastructure/group_achievements/family_group_achievements_api.dart';
import 'package:ecomind_parents/features/users/infrastructure/group_achievements/family_group_achievements_repository.dart';
import 'package:ecomind_parents/features/users/infrastructure/group_achievements/group_achievements_repository_impl.dart';
import 'package:ecomind_parents/features/users/infrastructure/local/achievement_share_dao.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/gamification_api.dart';
import 'package:ecomind_parents/features/users/presentation/achievement_share/achievement_share_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/group_achievements/group_achievements_view_model.dart';
import 'package:get_it/get_it.dart';

import 'progress/application/get_gamification_progress_use_case.dart';
import 'progress/infrastructure/gamification_progress_repository_impl.dart';
import 'progress/infrastructure/remote/gamification_progress_api.dart';
import 'progress/presentation/gamification_summary_view_model.dart';
import 'rewards/reward_history_dependencies.dart';

void registerGamificationDependencies(GetIt locator) {
  registerRewardHistoryDependencies(locator);
  locator.registerLazySingleton<CommunityRepository>(
    () => CommunityRepository(sessionRepository: locator<SessionRepository>()),
  );
  locator.registerLazySingleton<GamificationProgressApi>(
    () => GamificationProgressApi(client: http.Client()),
  );
  locator.registerLazySingleton<GetGamificationProgressUseCase>(
    () => GetGamificationProgressUseCase(
      repository: GamificationProgressRepositoryImpl(
        api: locator<GamificationProgressApi>(),
      ),
    ),
  );
  locator.registerFactory<GamificationSummaryViewModel>(
    () => GamificationSummaryViewModel(
      sessionRepository: locator<SessionRepository>(),
      getProgress: locator<GetGamificationProgressUseCase>(),
    ),
  );
  locator.registerLazySingleton<GroupAchievementsUseCases>(() {
    final sessions = locator<SessionRepository>();
    return GroupAchievementsUseCases(
      repository: GroupAchievementsRepositoryImpl(
        sessions: sessions,
        family: FamilyGroupAchievementsRepository(
          families: locator<FamilyRepository>(),
          sessions: sessions,
          api: FamilyGroupAchievementsApi(),
        ),
        communities: locator<CommunityRepository>(),
        api: locator<GamificationApi>(),
      ),
    );
  });
  locator.registerFactory<GroupAchievementsViewModel>(
    () => GroupAchievementsViewModel(
      useCases: locator<GroupAchievementsUseCases>(),
      sessions: locator<SessionRepository>(),
    ),
  );
  locator.registerLazySingleton<AchievementShareRepository>(
    () => AchievementShareRepositoryImpl(
      sessions: locator<SessionRepository>(),
      communities: locator<CommunityRepository>(),
      api: locator<GamificationApi>(),
      dao: AchievementShareDao(locator<AppDatabase>()),
    ),
  );
  locator.registerFactoryParam<AchievementShareViewModel, String, void>(
    (awardId, _) => AchievementShareViewModel(
      repository: locator<AchievementShareRepository>(),
      awardId: awardId,
    ),
  );
}
