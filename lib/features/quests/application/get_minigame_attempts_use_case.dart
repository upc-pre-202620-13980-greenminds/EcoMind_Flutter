import '../domain/minigame_repository.dart';
import '../domain/minigame.dart';

class GetMinigameAttemptsUseCase {
  const GetMinigameAttemptsUseCase({required this.repository});
  final MinigameRepository repository;
  Future<List<MinigameAttempt>> execute(int minigameId) =>
      repository.attempts(minigameId);
}
