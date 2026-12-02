import '../domain/minigame_repository.dart';
import '../domain/minigame.dart';

class GetMinigameRewardUseCase {
  const GetMinigameRewardUseCase({required this.repository});
  final MinigameRepository repository;
  Future<MinigameReward?> execute(MinigameAttempt attempt) =>
      repository.rewardFor(attempt);
}
