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

  factory MinigameAttempt.fromJson(Map<String, dynamic> json) =>
      MinigameAttempt(
        id: json['id'] as int,
        questId: json['questId'] as int,
        status: json['status'] as String,
        score: json['score'] as int?,
        successful: json['successful'] as bool?,
        endDate: DateTime.tryParse(json['endDate'] as String? ?? ''),
      );

  final int id;
  final int questId;
  final String status;
  final int? score;
  final bool? successful;
  final DateTime? endDate;
}

typedef MinigameReward = ({int ecopoints, int gems});
