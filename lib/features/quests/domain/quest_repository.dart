import 'family_plan_repository.dart';
import 'collaborative_quest_repository.dart';
import 'quest.dart';
import 'quest_filters.dart';

abstract class QuestRepository {
  FamilyPlanRepository get familyPlans;
  CollaborativeQuestRepository get collaborative;
  void invalidateCatalog();
  void invalidateProgress();
  Future<Quest> getQuest(int questId);
  Future<List<Quest>> searchFamily(String title);
  Future<QuestAssignment> familyAssignment(int questId, int sessionId);
  Future<List<Quest>> getCatalog();
  Future<List<Quest>> search(
    String title, {
    QuestFilters filters = const QuestFilters(),
  });
  Future<List<PendingQuest>> getPending();
  Future<List<QuestProgressEntry>> getProgress();
  Future<QuestDetails> getDetails(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
    int? expectedSessionId,
  });
  Future<QuestAssignment> start(int questId);
  Future<QuestActivitySubmission> submit(
    int activityId,
    Map<String, Object> value,
  );
  Future<void> finish(int assignmentId);
}
