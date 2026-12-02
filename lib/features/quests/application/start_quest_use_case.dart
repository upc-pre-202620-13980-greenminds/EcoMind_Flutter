import '../domain/quest_repository.dart';
import '../domain/quest.dart';

class StartQuestUseCase {
  const StartQuestUseCase({required this.repository});
  final QuestRepository repository;
  Future<QuestAssignment> execute(int questId) => repository.start(questId);
}
