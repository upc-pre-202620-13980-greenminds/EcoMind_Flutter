import '../domain/quest_repository.dart';
import '../domain/quest.dart';

class GetQuestCatalogUseCase {
  const GetQuestCatalogUseCase({required this.repository});
  final QuestRepository repository;
  Future<List<Quest>> execute() => repository.getCatalog();
}
