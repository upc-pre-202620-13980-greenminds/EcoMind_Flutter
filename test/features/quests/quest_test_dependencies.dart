import 'package:ecomind_parents/features/quests/presentation/quest_feature_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/collaborative_quest_view_model.dart';
import 'package:ecomind_parents/features/quests/application/collaborative_quest_use_cases.dart';
import 'package:ecomind_parents/features/quests/domain/collaborative_quest_repository.dart';

import 'dart:math';

import 'package:ecomind_parents/core/quests_dependencies.dart';
import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/quests/application/get_pending_quests_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_quest_catalog_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_quest_details_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_quest_progress_use_case.dart';
import 'package:ecomind_parents/features/quests/application/start_quest_use_case.dart';
import 'package:ecomind_parents/features/quests/application/submit_quest_activity_use_case.dart';
import 'package:ecomind_parents/features/quests/application/complete_quest_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_minigame_use_case.dart';
import 'package:ecomind_parents/features/quests/application/start_minigame_attempt_use_case.dart';
import 'package:ecomind_parents/features/quests/application/finish_minigame_attempt_use_case.dart';
import 'package:ecomind_parents/features/quests/application/cancel_minigame_attempt_use_case.dart';
import 'package:ecomind_parents/features/quests/application/get_minigame_reward_use_case.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest_repository.dart';
import 'package:ecomind_parents/features/quests/domain/minigame_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_progress_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quests_home_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_view_model.dart';

QuestDetailsViewModel detailsModel(
  QuestRepository repository,
  Quest quest, {
  int? assignmentId,
}) => QuestDetailsViewModel(
  quest: quest,
  initialAssignmentId: assignmentId,
  feature: featureModel(repository),
  getDetails: GetQuestDetailsUseCase(repository: repository),
  startQuest: StartQuestUseCase(repository: repository),
  submitActivity: SubmitQuestActivityUseCase(repository: repository),
  completeQuest: CompleteQuestUseCase(repository: repository),
);
QuestsHomeViewModel homeModel(QuestRepository repository) =>
    QuestsHomeViewModel(
      feature: featureModel(repository),
      getPending: GetPendingQuestsUseCase(repository: repository),
      getCatalog: GetQuestCatalogUseCase(repository: repository),
    );
QuestProgressViewModel progressModel(QuestRepository repository) =>
    QuestProgressViewModel(
      feature: featureModel(repository),
      getProgress: GetQuestProgressUseCase(repository: repository),
    );
CollectWasteViewModel wasteModel({
  required MinigameRepository repository,
  required int questId,
  required int minigameId,
  Random? random,
  int Function()? elapsedMilliseconds,
}) => CollectWasteViewModel(
  quest: Quest(
    id: questId,
    title: 'Recoge residuos',
    description: '',
    theme: 'MINIGAME',
    type: 'MINIGAME',
    minigameId: minigameId,
  ),
  getMinigame: GetMinigameUseCase(repository: repository),
  startAttempt: StartMinigameAttemptUseCase(repository: repository),
  finishAttempt: FinishMinigameAttemptUseCase(repository: repository),
  cancelAttempt: CancelMinigameAttemptUseCase(repository: repository),
  getReward: GetMinigameRewardUseCase(repository: repository),
  random: random,
  elapsedMilliseconds: elapsedMilliseconds,
);

void registerQuestNavigation(
  QuestRepository repository, {
  MinigameRepository? minigames,
}) {
  getIt.registerSingleton<QuestRepository>(repository);
  if (minigames != null) getIt.registerSingleton<MinigameRepository>(minigames);
  registerQuestUseCases(getIt);
  registerQuestViewModels(getIt);
}

QuestFeatureViewModel featureModel(QuestRepository repository) =>
    QuestFeatureViewModel(repository: repository);
CollaborativeQuestViewModel partyModel(
  CollaborativeQuestRepository repository,
) => CollaborativeQuestViewModel(
  useCases: CollaborativeQuestUseCases(repository: repository),
);
