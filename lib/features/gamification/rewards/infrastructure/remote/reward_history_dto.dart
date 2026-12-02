import '../../domain/reward_history.dart';

class RewardHistoryPageDto {
  const RewardHistoryPageDto._(this.items, this.page, this.size, this.hasNext);

  factory RewardHistoryPageDto.fromJson(Map<String, dynamic> json) {
    if (json case {
      'items': final List<dynamic> items,
      'page': final int page,
      'size': final int size,
      'hasNext': final bool hasNext,
    }) {
      return RewardHistoryPageDto._(
        items.map(RewardHistoryEntryDto.fromJson).toList(),
        page,
        size,
        hasNext,
      );
    }
    throw const FormatException('Invalid reward history page');
  }

  final List<RewardHistoryEntryDto> items;
  final int page;
  final int size;
  final bool hasNext;

  RewardHistoryPageData toDomain() => RewardHistoryPageData(
    items: items.map((item) => item.toDomain()).toList(),
    page: page,
    size: size,
    hasNext: hasNext,
  );
}

class RewardHistoryEntryDto {
  const RewardHistoryEntryDto._(
    this.id,
    this.source,
    this.beneficiary,
    this.baseReward,
    this.grantedReward,
    this.occurredAt,
  );

  factory RewardHistoryEntryDto.fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'source': {
        'type': final String source,
        'executionId': final String executionId,
      },
      'beneficiary': {
        'type': final String beneficiary,
        'id': final int beneficiaryId,
      },
      'baseReward': {
        'ecopoints': final int basePoints,
        'gems': final int baseGems,
      },
      'grantedReward': {'ecopoints': final int points, 'gems': final int gems},
      'occurredAt': final String occurredAt,
    }) {
      return RewardHistoryEntryDto._(
        id,
        (type: source, executionId: executionId),
        (type: beneficiary, id: beneficiaryId),
        (ecopoints: basePoints, gems: baseGems),
        (ecopoints: points, gems: gems),
        DateTime.parse(occurredAt).toUtc(),
      );
    }
    throw const FormatException('Invalid reward history entry');
  }

  final String id;
  final RewardSource source;
  final RewardBeneficiary beneficiary;
  final RewardAmount baseReward;
  final RewardAmount grantedReward;
  final DateTime occurredAt;

  RewardHistoryEntry toDomain() => RewardHistoryEntry(
    id: id,
    source: source,
    beneficiary: beneficiary,
    baseReward: baseReward,
    grantedReward: grantedReward,
    occurredAt: occurredAt,
  );
}
