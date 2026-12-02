import 'package:ecomind_parents/core/async_cache.dart';

import 'quests_http_client.dart';

class QuestApi {
  QuestApi({required this.client});
  final QuestsHttpClient client;
  final _metadata = AsyncCache(), _state = AsyncCache();
  void invalidateCatalog() => _metadata.clear();
  void invalidateProgress() => _state.clear();
  Future<dynamic> request(
    String token,
    String path, {
    required int accountId,
    Map<String, String>? query,
    Map<String, Object>? body,
    bool allowNotFound = false,
  }) async {
    Future<dynamic> send() => client.request(
      token,
      path,
      query: query,
      body: body,
      allowNotFound: allowNotFound,
    );
    if (body != null) {
      invalidateProgress();
      try {
        return await send();
      } finally {
        invalidateProgress();
      }
    }
    final key = (accountId, path, query.toString(), allowNotFound);
    if (path == '/quests' ||
        (path.startsWith('/quests/') && path != '/quests/search') ||
        path.startsWith('/activities/quest/')) {
      return _metadata.read(key, send, lifetime: const Duration(minutes: 2));
    }
    return _state.read(key, send);
  }

  Future<List<dynamic>> catalog(String token) async =>
      await client.request(token, '/quests') as List;
  Future<List<dynamic>> search(String token, String title) async =>
      await client.request(token, '/quests/search', query: {'title': title})
          as List;
  Future<Map<String, dynamic>?> quest(String token, int id) async =>
      await client.request(token, '/quests/$id', allowNotFound: true)
          as Map<String, dynamic>?;
  Future<List<dynamic>> assignments(String token, String status) async =>
      await client.request(token, '/quest-users/me/status/$status') as List;
  Future<Map<String, dynamic>?> findAssignment(
    String token,
    int questId,
    int? assignmentId,
  ) async => await client.request(
    token,
    assignmentId == null
        ? '/quest-users/me/quest/$questId'
        : '/quest-users/$assignmentId',
    allowNotFound: assignmentId == null,
  ) as Map<String, dynamic>?;
  Future<Map<String, dynamic>> assignment(
    String token,
    int assignmentId,
  ) async =>
      await client.request(token, '/quest-users/$assignmentId')
          as Map<String, dynamic>;
  Future<List<dynamic>> activities(String token, int questId) async =>
      await client.request(token, '/activities/quest/$questId') as List;
  Future<List<dynamic>> savedActivities(String token, int assignmentId) async =>
      await client.request(token, '/activity-users/quest-user/$assignmentId')
          as List;
  Future<Map<String, dynamic>> start(String token, int questId) async =>
      await client.request(token, '/quest-users', body: {'questId': questId})
          as Map<String, dynamic>;
  Future<Map<String, dynamic>> submit(
    String token,
    int activityId,
    Map<String, Object> value,
  ) async => await client.request(
    token,
    '/activity-users/$activityId/submit',
    body: {'data': value},
  ) as Map<String, dynamic>;
  Future<void> complete(String token, int assignmentId) async {
    await client.request(
      token,
      '/quest-users/$assignmentId/complete',
      body: const {},
    );
  }
}
