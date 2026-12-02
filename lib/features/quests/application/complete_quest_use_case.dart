import '../domain/quest_repository.dart';

class CompleteQuestUseCase {
  const CompleteQuestUseCase({required this.repository});
  final QuestRepository repository;
  Future<void> execute(int assignmentId) => repository.finish(assignmentId);
}
