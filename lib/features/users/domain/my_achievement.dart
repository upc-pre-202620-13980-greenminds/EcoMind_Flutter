// Medal earned by the signed in user, read from Gamification
class MyAchievement {
  final String awardId;
  final String name;
  final String? metric;

  const new({required this.awardId, required this.name, this.metric});
}
