import 'reward_date_range.dart';
import 'reward_history.dart';

abstract interface class RewardHistoryRepository {
  Future<RewardHistoryPageData> getPage(
    RewardDateRange range,
    int page, {
    DateTime? asOf,
  });
}

enum RewardHistoryFailure {
  sessionExpired,
  forbidden,
  invalidRange,
  connection,
  unavailable,
}

class RewardHistoryException implements Exception {
  const RewardHistoryException(this.failure);

  final RewardHistoryFailure failure;
}
