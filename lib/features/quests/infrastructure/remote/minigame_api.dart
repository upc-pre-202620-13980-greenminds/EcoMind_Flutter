import 'quests_http_client.dart';

class MinigameApi {
  MinigameApi({required this.client});
  final QuestsHttpClient client;

  Future<Map<String, dynamic>> get(String token, int id) async =>
      await client.request(token, '/minigames/$id') as Map<String, dynamic>;
  Future<List<dynamic>> attempts(String token, int minigameId) async =>
      await client.request(
        token,
        '/minigame-attempts',
        query: {'minigameId': '$minigameId'},
      ) as List;
  Future<Map<String, dynamic>> start(String token, int questId) async =>
      await client.request(
        token,
        '/minigame-attempts',
        body: {'questId': questId},
      ) as Map<String, dynamic>;
  Future<Map<String, dynamic>> finish(
    String token,
    int attemptId,
    int score,
  ) async => await client.request(
    token,
    '/minigame-attempts/$attemptId/finish',
    body: {'score': score},
  ) as Map<String, dynamic>;
  Future<void> cancel(String token, int attemptId) async {
    await client.request(
      token,
      '/minigame-attempts/$attemptId/cancel',
      body: const {},
    );
  }
}
