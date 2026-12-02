import '../domain/quest_repository.dart';

class InvalidateQuestsUseCase {
  const InvalidateQuestsUseCase({required this.repository});
  final QuestRepository repository;
  void catalog() => repository.invalidateCatalog();
  void progress() => repository.invalidateProgress();
}
