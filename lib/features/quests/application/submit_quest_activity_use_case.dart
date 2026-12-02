import '../domain/quest_repository.dart';
import '../domain/quest.dart';

class SubmitQuestActivityUseCase {
  const SubmitQuestActivityUseCase({required this.repository});
  final QuestRepository repository;
  Future<QuestActivitySubmission> execute(
    int activityId,
    Map<String, Object> value,
  ) => repository.submit(activityId, value);
}
