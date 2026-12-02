import '../../domain/quest.dart';

QuestActivity activityFromJson(
  Map<String, dynamic> row,
  Map<String, dynamic>? saved,
) {
  final config = saved?['activityConfiguration'] as Map<String, dynamic>?;
  final prompt = saved?['activityDescription'] as String?;
  return QuestActivity(
    description: prompt == null || prompt.trim().isEmpty
        ? row['description'] as String
        : prompt,
    type: row['type'] as String,
    assignmentId: saved?['id'] as int?,
    isComplete: ((saved?['progress'] as num?) ?? 0) >= 100,
    minCharacters: config?['minCharacters'] as int? ?? 1,
    response: saved?['responseText'] as String?,
  );
}

Quest questFromJson(Map<String, dynamic> json) => Quest(
  id: json['id'] as int,
  title: json['title'] as String,
  description: json['description'] as String,
  theme: json['theme'] as String? ?? '',
  type: json['type'] as String,
  age: json['age'] as int?,
  minutes: json['time'] as int?,
  category: json['category'] as String?,
  imageUrl: json['image'] as String?,
  ecopoints: json['ecopoints'] as int? ?? 0,
  gems: json['gemReward'] as int? ?? 0,
  minigameId: json['minigameId'] as int?,
);

QuestAssignment assignmentFromJson(Map<String, dynamic> json) =>
    QuestAssignment(
      id: json['id'] as int,
      questId: json['questId'] as int,
      status: json['status'] as String,
      progress: (json['progress'] as num?)?.toDouble() ?? 0,
      collaborativeSessionId: json['collaborativeSessionId'] as int?,
      endDate: DateTime.tryParse(json['endDate'] as String? ?? ''),
      userId: json['userId'] as int?,
      syncStatus: json['syncStatus'] as String?,
      confirmedEcopoints: json['confirmedEcopoints'] as int?,
      confirmedGems: json['confirmedGems'] as int?,
    );
