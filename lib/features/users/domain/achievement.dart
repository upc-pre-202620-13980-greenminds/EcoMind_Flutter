class Achievement {
  final String achievementId;
  final String name;
  final String? description;
  final String? metric;
  final int? target;
  final bool active;
  final AchievementAward? award;

  const new({
    required this.achievementId,
    required this.name,
    this.description,
    this.metric,
    this.target,
    this.active = true,
    this.award,
  });

  String? get awardId => award?.id;
  DateTime? get awardedAt => award?.awardedAt;
  bool get isEarned => award != null;
}

class AchievementAward {
  final String id;
  final int beneficiaryId;
  final DateTime awardedAt;

  const new({
    required this.id,
    required this.beneficiaryId,
    required this.awardedAt,
  });
}
