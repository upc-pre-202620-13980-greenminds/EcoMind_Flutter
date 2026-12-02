/// Durable quest changes and their synchronization, independent of storage.
abstract class QuestSynchronizationRepository {
  Stream<void> get changes;
  Future<void> synchronize();
}
