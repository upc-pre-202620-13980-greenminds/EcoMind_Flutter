import '../domain/quest.dart';
import '../domain/quest_repository.dart';
import '../application/get_quest_use_case.dart';
import '../application/get_quest_details_use_case.dart';
import '../application/start_quest_use_case.dart';
import '../application/submit_quest_activity_use_case.dart';
import '../application/complete_quest_use_case.dart';
import '../application/search_quests_use_case.dart';
import '../application/get_quest_catalog_use_case.dart';
import '../application/get_pending_quests_use_case.dart';
import '../application/invalidate_quests_use_case.dart';
import '../application/family_plan_use_cases.dart';
import '../application/collaborative_quest_use_cases.dart';
import 'family_plan_view_model.dart';
import 'collaborative_quest_view_model.dart';
import 'quest_details_view_model.dart';
import 'quest_search_view_model.dart';

class QuestFeatureViewModel {
  QuestFeatureViewModel({required this._repository});
  final QuestRepository _repository;
  late final familyPlans = FamilyPlanViewModel(
    useCases: FamilyPlanUseCases(repository: _repository.familyPlans),
  );
  late final collaborative = CollaborativeQuestViewModel(
    useCases: CollaborativeQuestUseCases(repository: _repository.collaborative),
  );
  void invalidateCatalog() =>
      InvalidateQuestsUseCase(repository: _repository).catalog();
  void invalidateProgress() =>
      InvalidateQuestsUseCase(repository: _repository).progress();
  Future<Quest> getQuest(int id) =>
      GetQuestUseCase(repository: _repository).execute(id);
  Future<List<Quest>> getCatalog() =>
      GetQuestCatalogUseCase(repository: _repository).execute();
  Future<List<PendingQuest>> getPending() =>
      GetPendingQuestsUseCase(repository: _repository).execute();
  QuestDetailsViewModel details(
    Quest quest, {
    int? assignmentId,
    int? familyPlanId,
    int? familyPlanItemId,
  }) => QuestDetailsViewModel(
    quest: quest,
    initialAssignmentId: assignmentId,
    familyPlanId: familyPlanId,
    familyPlanItemId: familyPlanItemId,
    feature: this,
    getDetails: GetQuestDetailsUseCase(repository: _repository),
    startQuest: StartQuestUseCase(repository: _repository),
    submitActivity: SubmitQuestActivityUseCase(repository: _repository),
    completeQuest: CompleteQuestUseCase(repository: _repository),
  );
  QuestSearchViewModel search() => QuestSearchViewModel(
    searchQuests: SearchQuestsUseCase(repository: _repository),
    feature: this,
  );
}
