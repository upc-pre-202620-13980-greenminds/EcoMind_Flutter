import 'minigame.dart';

abstract class MinigameRepository {
  Future<Minigame> getMinigame(int id);
  Future<List<MinigameAttempt>> attempts(int minigameId);
  Future<MinigameAttempt> start(int questId, int minigameId);
  Future<MinigameAttempt> finish(int attemptId, int minigameId, int score);
  Future<void> cancel(int attemptId, int minigameId);
  Future<MinigameReward?> rewardFor(MinigameAttempt attempt);
}
