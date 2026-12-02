enum RankingType { local, global, friends, families }

enum RankingPeriod {
  daily,
  weekly,
  monthly,
  allTime;

  DateTime? start(DateTime now) {
    final day = now.toLocal();
    return switch (this) {
      daily => DateTime(day.year, day.month, day.day),
      weekly => DateTime(day.year, day.month, day.day - day.weekday + 1),
      monthly => DateTime(day.year, day.month),
      allTime => null,
    };
  }
}

class RankingEntry {
  const RankingEntry({
    required this.position,
    required this.name,
    required this.ecopoints,
    required this.isCurrent,
  });

  final int position;
  final String name;
  final int ecopoints;
  final bool isCurrent;
}

class Ranking {
  const Ranking({
    required this.entries,
    required this.currentEntry,
    this.hasRecentActivity = true,
    this.needsLocality = false,
  });

  const Ranking.locked()
    : entries = const [],
      currentEntry = null,
      hasRecentActivity = false,
      needsLocality = false;

  const Ranking.noLocality()
    : entries = const [],
      currentEntry = null,
      hasRecentActivity = true,
      needsLocality = true;

  final List<RankingEntry> entries;
  final RankingEntry? currentEntry;
  final bool hasRecentActivity;
  final bool needsLocality;
}
