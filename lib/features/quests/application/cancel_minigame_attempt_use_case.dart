import '../domain/minigame_repository.dart';

class CancelMinigameAttemptUseCase {
  const CancelMinigameAttemptUseCase({required this.repository});
  final MinigameRepository repository;
  Future<void> execute(int attemptId, int minigameId) =>
      repository.cancel(attemptId, minigameId);
}
