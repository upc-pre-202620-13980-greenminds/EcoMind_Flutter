typedef RewardSource = ({String type, String executionId});
typedef RewardBeneficiary = ({String type, int id});
typedef RewardAmount = ({int ecopoints, int gems});

class RewardHistoryEntry {
  const RewardHistoryEntry({
    required this.id,
    required this.source,
    required this.beneficiary,
    required this.baseReward,
    required this.grantedReward,
    required this.occurredAt,
  });

  final String id;
  final RewardSource source;
  final RewardBeneficiary beneficiary;
  final RewardAmount baseReward;
  final RewardAmount grantedReward;
  final DateTime occurredAt;
}

class RewardHistoryPageData {
  RewardHistoryPageData({
    required List<RewardHistoryEntry> items,
    required this.page,
    required this.size,
    required this.hasNext,
  }) : items = List.unmodifiable(items);

  final List<RewardHistoryEntry> items;
  final int page;
  final int size;
  final bool hasNext;
}
