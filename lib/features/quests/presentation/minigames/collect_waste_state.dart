import '../../domain/collect_waste_round.dart';
import '../../domain/minigame.dart';
import '../../domain/quest_exception.dart';

enum WastePhase { loading, playing, result, unsupported, error, closed }

enum WasteAction { start, finish, cancel }

class CollectWasteState {
  const CollectWasteState({
    required this.phase,
    required this.action,
    this.error,
    this.target = const WasteTarget(0, 0, 0),
    this.seconds = 20,
    this.score = 0,
    this.minScore = 0,
    this.result,
    this.reward,
    this.checkingReward = false,
  });
  final WastePhase phase;
  final WasteAction action;
  final QuestError? error;
  final WasteTarget target;
  final int seconds, score, minScore;
  final MinigameAttempt? result;
  final MinigameReward? reward;
  final bool checkingReward;
}
