class GamificationProgress {
  const GamificationProgress({
    required this.userId,
    required this.totalEcopoints,
    required this.currentStreak,
    required this.longestStreak,
    this.lastActivityDate,
    this.lastProtectedDate,
    this.nextWeeklyBonus,
    this.weeklyBonusPending = false,
  });

  final int userId;
  final int totalEcopoints;
  final int currentStreak;
  final int longestStreak;
  final WeeklyStreakBonus? nextWeeklyBonus;
  final bool weeklyBonusPending;

  // Calendar dates stored at UTC midnight to preserve the service's day.
  final DateTime? lastActivityDate;
  final DateTime? lastProtectedDate;

  bool get hasNoActivity =>
      totalEcopoints == 0 &&
      currentStreak == 0 &&
      longestStreak == 0 &&
      lastActivityDate == null &&
      lastProtectedDate == null;
}

class WeeklyStreakBonus {
  const WeeklyStreakBonus({
    required this.requiredStreakDays,
    required this.activityDaysRemaining,
    required this.ecopoints,
  });

  final int requiredStreakDays;
  final int activityDaysRemaining;
  final int ecopoints;
}
