import '../../domain/minigame.dart';

MinigameAttempt minigameAttemptFromJson(Map<String, dynamic> json) =>
    MinigameAttempt(
      id: json['id'] as int,
      questId: json['questId'] as int,
      status: json['status'] as String,
      score: json['score'] as int?,
      successful: json['successful'] as bool?,
      endDate: DateTime.tryParse(json['endDate'] as String? ?? ''),
    );

Minigame minigameFromJson(Map<String, dynamic> json) => Minigame(
  url: json['url'] as String,
  minScore:
      (json['completionRules'] as Map<String, dynamic>?)?['minScore'] as int?,
);
