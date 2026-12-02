import '../domain/quest_repository.dart';
import '../domain/quest.dart';
import '../domain/quest_filters.dart';

class SearchQuestsUseCase {
  const SearchQuestsUseCase({required this.repository});
  final QuestRepository repository;
  Future<List<Quest>> execute(
    String title, {
    QuestFilters filters = const QuestFilters(),
  }) => repository.search(title, filters: filters);
}
