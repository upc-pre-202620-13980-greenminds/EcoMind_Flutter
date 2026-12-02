enum AchievementGroupType { family, community }

typedef AchievementGroupKey = ({AchievementGroupType type, int id});

class AchievementGroup {
  const AchievementGroup({required this.key, required this.name});

  final AchievementGroupKey key;
  final String name;
}

class GroupAchievement {
  const GroupAchievement({this.name, this.description, this.awardedAt});

  // A historical award can outlive its catalog definition.
  final String? name;
  final String? description;
  final DateTime? awardedAt;

  bool get isEarned => awardedAt != null;
}
