class Minigame {
  const Minigame({required this.url, required this.minScore});

  final String url;
  final int? minScore;

  bool get isCollectWaste =>
      (url == '/games/collect-waste' || url == '/games/recoge-residuos') &&
      minScore != null &&
      minScore! >= 0;
}

class MinigameAttempt {
  const MinigameAttempt({
    required this.id,
    required this.questId,
    required this.status,
    this.score,
    this.successful,
    this.endDate,
  });

  final int id;
  final int questId;
  final String status;
  final int? score;
  final bool? successful;
  final DateTime? endDate;
}

typedef MinigameReward = ({int ecopoints, int gems});
