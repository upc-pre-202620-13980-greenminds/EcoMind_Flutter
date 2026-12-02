import '../../domain/gamification_progress.dart';

class GamificationProgressDto {
  GamificationProgressDto.fromJson(Map<String, dynamic> json)
    : userId = _readInt(json, 'userId'),
      totalEcopoints = _readInt(json, 'totalEcopoints'),
      currentStreak = _readInt(json, 'currentStreak'),
      longestStreak = _readInt(json, 'longestStreak'),
      lastActivityDate = _readDate(json, 'lastActivityDate'),
      lastProtectedDate = _readDate(json, 'lastProtectedDate'),
      nextWeeklyBonus = _readNextWeeklyBonus(
        json['nextWeeklyBonus'],
        _readInt(json, 'currentStreak'),
      ),
      weeklyBonusPending =
          json.containsKey('nextWeeklyBonus') &&
          json['nextWeeklyBonus'] == null;

  final int userId;
  final int totalEcopoints;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActivityDate;
  final DateTime? lastProtectedDate;
  final WeeklyStreakBonus? nextWeeklyBonus;
  final bool weeklyBonusPending;

  static final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static int _readInt(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value is! int || value < 0) {
      throw FormatException('Invalid progress field: $field');
    }
    return value;
  }

  static WeeklyStreakBonus? _readNextWeeklyBonus(Object? value, int streak) {
    if (value is! Map<String, dynamic>) return null;
    final goal = value['requiredStreakDays'];
    final remaining = value['activityDaysRemaining'];
    final points = value['ecopoints'];
    if (goal is! int ||
        remaining is! int ||
        points is! int ||
        remaining <= 0 ||
        points <= 0 ||
        goal != streak + remaining) {
      return null;
    }
    return WeeklyStreakBonus(
      requiredStreakDays: goal,
      activityDaysRemaining: remaining,
      ecopoints: points,
    );
  }

  static DateTime? _readDate(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value == null) return null;
    if (value is! String || !_datePattern.hasMatch(value)) {
      throw FormatException('Invalid progress date: $field');
    }
    final date = DateTime.parse('${value}T00:00:00Z');
    if (!date.toIso8601String().startsWith(value)) {
      throw FormatException('Invalid progress date: $field');
    }
    return date;
  }

  GamificationProgress toDomain() => GamificationProgress(
    userId: userId,
    totalEcopoints: totalEcopoints,
    currentStreak: currentStreak,
    longestStreak: longestStreak,
    lastActivityDate: lastActivityDate,
    lastProtectedDate: lastProtectedDate,
    nextWeeklyBonus: nextWeeklyBonus,
    weeklyBonusPending: weeklyBonusPending,
  );
}
