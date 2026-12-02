import 'package:ecomind_parents/features/quests/presentation/quest_feature_view_model.dart';
import 'package:get_it/get_it.dart';

import 'app_database.dart';
import '../features/quests/domain/quest_synchronization_repository.dart';
import '../features/quests/application/synchronize_quests_use_case.dart';
import '../features/quests/application/quest_sync_coordinator.dart';
import '../features/quests/infrastructure/local/quest_offline_dao.dart';
import '../features/quests/infrastructure/offline_quest_repository.dart';

import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest_repository.dart';
import 'package:ecomind_parents/features/quests/domain/family_plan_repository.dart';
import 'package:ecomind_parents/features/quests/domain/collaborative_quest_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/family_plan_repository_impl.dart';
import 'package:ecomind_parents/features/quests/infrastructure/collaborative_quest_repository_impl.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/family_plan_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/collaborative_quest_api.dart';
import 'package:ecomind_parents/features/quests/domain/minigame_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository_impl.dart';
import 'package:ecomind_parents/features/quests/infrastructure/minigame_repository_impl.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quest_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/minigame_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/minigame_reward_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quests_http_client.dart';
import 'package:ecomind_parents/features/quests/presentation/quests_home_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_search_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_progress_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_view_model.dart';
import 'package:ecomind_parents/features/quests/application/cancel_minigame_attempt_use_case.dart';
import 'package:ecomind_parents/features/quests/application/complete_quest_use_case.dart';
import 'package:ecomind_parents/features/quests/application/finish_minigame_attempt_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_minigame_attempts_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_minigame_reward_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_minigame_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_pending_quests_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_quest_catalog_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_quest_details_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_quest_progress_use_case.dart';
import 'package:ecomind_parents/features/quests/application/search_quests_use_case.dart';
import 'package:ecomind_parents/features/quests/application/start_minigame_attempt_use_case.dart';
import 'package:ecomind_parents/features/quests/application/start_quest_use_case.dart';
import 'package:ecomind_parents/features/quests/application/submit_quest_activity_use_case.dart';

void registerQuestsDependencies(GetIt locator) {
  locator.registerLazySingleton<QuestOfflineDao>(
    () => QuestOfflineDao(locator<AppDatabase>()),
  );
  locator.registerLazySingleton<OfflineQuestRepository>(
    () => OfflineQuestRepository(
      remote: QuestRepositoryImpl(
        api: locator<QuestApi>(),
        sessionRepository: locator<SessionRepository>(),
        familyPlans: () => locator<FamilyPlanRepository>(),
        collaborative: locator<CollaborativeQuestRepository>(),
      ),
      sessions: locator<SessionRepository>(),
      cache: locator<QuestOfflineDao>(),
      rewards: locator<MinigameRewardApi>(),
    ),
    dispose: (repository) => repository.dispose(),
  );
  locator.registerLazySingleton<QuestsHttpClient>(() => QuestsHttpClient());
  locator.registerLazySingleton<QuestApi>(
    () => QuestApi(client: locator<QuestsHttpClient>()),
  );
  locator.registerLazySingleton<MinigameApi>(
    () => MinigameApi(client: locator<QuestsHttpClient>()),
  );
  locator.registerLazySingleton<MinigameRewardApi>(
    () => MinigameRewardApi(client: locator<QuestsHttpClient>()),
  );
  locator.registerLazySingleton<QuestRepository>(
    () => locator<OfflineQuestRepository>(),
  );
  locator.registerLazySingleton<QuestSynchronizationRepository>(
    () => locator<OfflineQuestRepository>(),
  );
  locator.registerLazySingleton<QuestSyncCoordinator>(
    () => QuestSyncCoordinator(
      synchronizeQuests: locator<SynchronizeQuestsUseCase>(),
    ),
    dispose: (coordinator) => coordinator.dispose(),
  );
  locator.registerLazySingleton<FamilyPlanApi>(
    () => FamilyPlanApi(client: locator<QuestsHttpClient>()),
  );
  locator.registerLazySingleton<CollaborativeQuestApi>(
    () => CollaborativeQuestApi(client: locator<QuestsHttpClient>()),
  );
  locator.registerLazySingleton<FamilyPlanRepository>(
    () => FamilyPlanRepositoryImpl(
      sessions: locator<SessionRepository>(),
      quests: locator<QuestRepository>(),
      api: locator<FamilyPlanApi>(),
    ),
  );
  locator.registerLazySingleton<CollaborativeQuestRepository>(
    () => CollaborativeQuestRepositoryImpl(
      sessionRepository: locator<SessionRepository>(),
      api: locator<CollaborativeQuestApi>(),
    ),
  );
  locator.registerLazySingleton<MinigameRepository>(
    () => MinigameRepositoryImpl(
      api: locator<MinigameApi>(),
      rewards: locator<MinigameRewardApi>(),
      sessionRepository: locator<SessionRepository>(),
    ),
  );
  registerQuestUseCases(locator);
  registerQuestViewModels(locator);
}

void registerQuestUseCases(GetIt locator) {
  locator.registerLazySingleton<SynchronizeQuestsUseCase>(
    () => SynchronizeQuestsUseCase(
      repository: locator<QuestSynchronizationRepository>(),
    ),
  );
  locator.registerLazySingleton<CancelMinigameAttemptUseCase>(
    () =>
        CancelMinigameAttemptUseCase(repository: locator<MinigameRepository>()),
  );
  locator.registerLazySingleton<CompleteQuestUseCase>(
    () => CompleteQuestUseCase(repository: locator<QuestRepository>()),
  );
  locator.registerLazySingleton<FinishMinigameAttemptUseCase>(
    () =>
        FinishMinigameAttemptUseCase(repository: locator<MinigameRepository>()),
  );
  locator.registerLazySingleton<GetMinigameAttemptsUseCase>(
    () => GetMinigameAttemptsUseCase(repository: locator<MinigameRepository>()),
  );
  locator.registerLazySingleton<GetMinigameRewardUseCase>(
    () => GetMinigameRewardUseCase(repository: locator<MinigameRepository>()),
  );
  locator.registerLazySingleton<GetMinigameUseCase>(
    () => GetMinigameUseCase(repository: locator<MinigameRepository>()),
  );
  locator.registerLazySingleton<GetPendingQuestsUseCase>(
    () => GetPendingQuestsUseCase(repository: locator<QuestRepository>()),
  );
  locator.registerLazySingleton<GetQuestCatalogUseCase>(
    () => GetQuestCatalogUseCase(repository: locator<QuestRepository>()),
  );
  locator.registerLazySingleton<GetQuestDetailsUseCase>(
    () => GetQuestDetailsUseCase(repository: locator<QuestRepository>()),
  );
  locator.registerLazySingleton<GetQuestProgressUseCase>(
    () => GetQuestProgressUseCase(repository: locator<QuestRepository>()),
  );
  locator.registerLazySingleton<SearchQuestsUseCase>(
    () => SearchQuestsUseCase(repository: locator<QuestRepository>()),
  );
  locator.registerLazySingleton<StartMinigameAttemptUseCase>(
    () =>
        StartMinigameAttemptUseCase(repository: locator<MinigameRepository>()),
  );
  locator.registerLazySingleton<StartQuestUseCase>(
    () => StartQuestUseCase(repository: locator<QuestRepository>()),
  );
  locator.registerLazySingleton<SubmitQuestActivityUseCase>(
    () => SubmitQuestActivityUseCase(repository: locator<QuestRepository>()),
  );
}

void registerQuestViewModels(GetIt locator) {
  locator.registerFactory<QuestFeatureViewModel>(
    () => QuestFeatureViewModel(repository: locator<QuestRepository>()),
  );
  locator.registerFactory<QuestsHomeViewModel>(
    () => QuestsHomeViewModel(
      feature: locator<QuestFeatureViewModel>(),
      getPending: locator<GetPendingQuestsUseCase>(),
      getCatalog: locator<GetQuestCatalogUseCase>(),
    ),
  );
  locator.registerFactory<QuestProgressViewModel>(
    () => QuestProgressViewModel(
      getProgress: locator<GetQuestProgressUseCase>(),
      feature: locator<QuestFeatureViewModel>(),
    ),
  );
  locator.registerFactory<QuestSearchViewModel>(
    () => QuestSearchViewModel(
      searchQuests: locator<SearchQuestsUseCase>(),
      feature: locator<QuestFeatureViewModel>(),
    ),
  );
  locator.registerFactoryParam<QuestDetailsViewModel, Quest, int?>(
    (quest, assignmentId) => QuestDetailsViewModel(
      quest: quest,
      initialAssignmentId: assignmentId,
      feature: locator<QuestFeatureViewModel>(),
      getDetails: locator<GetQuestDetailsUseCase>(),
      startQuest: locator<StartQuestUseCase>(),
      submitActivity: locator<SubmitQuestActivityUseCase>(),
      completeQuest: locator<CompleteQuestUseCase>(),
    ),
  );
  locator.registerFactoryParam<CollectWasteViewModel, Quest, void>(
    (quest, _) => CollectWasteViewModel(
      quest: quest,
      getMinigame: locator<GetMinigameUseCase>(),
      startAttempt: locator<StartMinigameAttemptUseCase>(),
      finishAttempt: locator<FinishMinigameAttemptUseCase>(),
      cancelAttempt: locator<CancelMinigameAttemptUseCase>(),
      getReward: locator<GetMinigameRewardUseCase>(),
    ),
  );
}
