import 'package:ecomind_parents/features/quests/infrastructure/remote/minigame_reward_api.dart';

import 'reward_history_dto.dart';

class RewardHistoryApi {
  const RewardHistoryApi({required this._rewards});

  final MinigameRewardApi _rewards;

  Future<RewardHistoryPageDto> getPage(
    String accessToken, {
    required DateTime from,
    required DateTime to,
    required int page,
  }) async {
    // The shared endpoint defaults to the authenticated USER and 20 entries.
    final json = await _rewards.history(
      accessToken,
      from: from,
      to: to,
      page: page,
    );
    final result = RewardHistoryPageDto.fromJson(json);
    if (result.page != page) {
      throw const FormatException('Unexpected reward history page number');
    }
    return result;
  }
}
