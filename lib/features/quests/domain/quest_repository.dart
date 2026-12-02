import 'quest.dart';
import 'quest_filters.dart';

abstract class QuestRepository {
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
  });
  Future<QuestAssignment> start(int questId);
  Future<QuestActivitySubmission> submit(
    int activityId,
    Map<String, Object> value,
  );
  Future<void> finish(int assignmentId);
}
