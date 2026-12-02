import 'quests_http_client.dart';

// Adapter to the Gamification read contract; Quests never grants rewards locally.
class MinigameRewardApi {
  MinigameRewardApi({required this.client});
  final QuestsHttpClient client;

  Future<Map<String, dynamic>> history(
    String token, {
    required DateTime from,
    required DateTime to,
    required int page,
  }) async => await client.request(
    token,
    '/gamification/rewards',
    query: {
      'from': from.toIso8601String(),
      'to': to.toIso8601String(),
      'page': '$page',
    },
  ) as Map<String, dynamic>;
}
