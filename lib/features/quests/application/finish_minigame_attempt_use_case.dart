import '../domain/minigame_repository.dart';
import '../domain/minigame.dart';

class FinishMinigameAttemptUseCase {
  const FinishMinigameAttemptUseCase({required this.repository});
  final MinigameRepository repository;
  Future<MinigameAttempt> execute(int attemptId, int minigameId, int score) =>
      repository.finish(attemptId, minigameId, score);
}
