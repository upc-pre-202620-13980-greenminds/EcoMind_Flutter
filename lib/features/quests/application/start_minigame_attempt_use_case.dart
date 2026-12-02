import '../domain/minigame_repository.dart';
import '../domain/minigame.dart';

class StartMinigameAttemptUseCase {
  const StartMinigameAttemptUseCase({required this.repository});
  final MinigameRepository repository;
  Future<MinigameAttempt> execute(int questId, int minigameId) =>
      repository.start(questId, minigameId);
}
