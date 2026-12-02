import 'package:ecomind_parents/core/quests_dependencies.dart';
import 'package:ecomind_parents/core/app_database.dart';
import 'package:ecomind_parents/features/quests/application/quest_sync_coordinator.dart';
import 'package:ecomind_parents/features/quests/application/synchronize_quests_use_case.dart';
import 'package:ecomind_parents/features/quests/domain/quest_synchronization_repository.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest_repository.dart';
import 'package:ecomind_parents/features/quests/domain/family_plan_repository.dart';
import 'package:ecomind_parents/features/quests/domain/collaborative_quest_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'minigame_repository_test.dart' show TestSessions;

void main() {
  test('the composition root resolves quests, family plans and collaboration without a cycle', () async {
    final locator = GetIt.asNewInstance();
    locator.registerSingleton<AppDatabase>(AppDatabase());
    locator.registerSingleton<SessionRepository>(TestSessions());
    registerQuestsDependencies(locator);
    final repository = locator<QuestRepository>();
    final synchronizeQuests = locator<SynchronizeQuestsUseCase>();
    expect(
      synchronizeQuests.repository,
      same(locator<QuestSynchronizationRepository>()),
    );
    expect(synchronizeQuests.repository, same(repository));
    expect(
      locator<QuestSyncCoordinator>().synchronizeQuests,
      same(synchronizeQuests),
    );
    expect(repository.familyPlans, same(locator<FamilyPlanRepository>()));
    expect(
      repository.collaborative,
      same(locator<CollaborativeQuestRepository>()),
    );
    const quest = Quest(
      id: 2,
      title: 'Juego',
      description: '',
      theme: 'MINIGAME',
      type: 'MINIGAME',
      minigameId: 8,
    );
    final details = locator<QuestDetailsViewModel>(param1: quest);
    final game = locator<CollectWasteViewModel>(param1: quest);
    expect(details.feature, isNotNull);
    expect(game.quest.minigameId, 8);
    details.dispose();
    game.dispose();
    await locator.reset();
  });
}
