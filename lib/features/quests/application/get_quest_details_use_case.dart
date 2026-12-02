import '../domain/quest_repository.dart';
import '../domain/quest.dart';

class GetQuestDetailsUseCase {
  const GetQuestDetailsUseCase({required this.repository});
  final QuestRepository repository;
  Future<QuestDetails> execute(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
  }) => repository.getDetails(
    quest,
    assignmentId: assignmentId,
    knownAssignment: knownAssignment,
  );
}
