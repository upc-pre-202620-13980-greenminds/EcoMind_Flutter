import '../domain/quest_repository.dart';
import '../domain/quest.dart';

class GetPendingQuestsUseCase {
  const GetPendingQuestsUseCase({required this.repository});
  final QuestRepository repository;
  Future<List<PendingQuest>> execute() => repository.getPending();
}
