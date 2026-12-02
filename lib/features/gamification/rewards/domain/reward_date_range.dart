/// Local calendar days, inclusive at both ends in the date selector.
class RewardDateRange {
  RewardDateRange(DateTime start, DateTime end)
    : start = _localDay(start),
      end = _localDay(end) {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('The end date must be on or after the start date.');
    }
  }

  factory RewardDateRange.lastThirtyDays(DateTime now) {
    final today = _localDay(now);
    return RewardDateRange(
      DateTime(today.year, today.month, today.day - 29),
      today,
    );
  }

  final DateTime start;
  final DateTime end;

  DateTime get fromUtc => start.toUtc();

  // Advance by calendar day before converting, since a local day may not last 24 hours.
  DateTime get toUtc => DateTime(end.year, end.month, end.day + 1).toUtc();

  static DateTime _localDay(DateTime instant) {
    final local = instant.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  @override
  bool operator ==(Object other) =>
      other is RewardDateRange && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start, end);
}
