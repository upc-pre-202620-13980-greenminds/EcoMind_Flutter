import '../domain/quest_synchronization_repository.dart';

class SynchronizeQuestsUseCase {
  const SynchronizeQuestsUseCase({required this.repository});
  final QuestSynchronizationRepository repository;

  Stream<void> get changes => repository.changes;
  Future<void> execute() => repository.synchronize();
}
