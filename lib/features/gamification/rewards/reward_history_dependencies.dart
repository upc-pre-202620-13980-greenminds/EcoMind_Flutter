import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/minigame_reward_api.dart';
import 'package:get_it/get_it.dart';

import 'domain/reward_history_repository.dart';
import 'infrastructure/remote/reward_history_api.dart';
import 'infrastructure/reward_history_repository_impl.dart';
import 'presentation/reward_history_view_model.dart';

void registerRewardHistoryDependencies(GetIt locator) {
  locator.registerLazySingleton<RewardHistoryApi>(
    () => RewardHistoryApi(rewards: locator<MinigameRewardApi>()),
  );
  locator.registerLazySingleton<RewardHistoryRepository>(
    () => RewardHistoryRepositoryImpl(
      api: locator<RewardHistoryApi>(),
      sessionRepository: locator<SessionRepository>(),
    ),
  );
  locator.registerFactory<RewardHistoryViewModel>(
    () =>
        RewardHistoryViewModel(repository: locator<RewardHistoryRepository>()),
  );
}
