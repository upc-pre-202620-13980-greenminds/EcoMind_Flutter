import '../domain/quest_repository.dart';
import '../domain/quest.dart';

class GetQuestUseCase {
  const GetQuestUseCase({required this.repository});
  final QuestRepository repository;
  Future<Quest> execute(int id) => repository.getQuest(id);
}
