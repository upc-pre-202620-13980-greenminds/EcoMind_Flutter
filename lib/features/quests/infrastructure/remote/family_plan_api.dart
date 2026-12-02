import 'quests_http_client.dart';

class FamilyPlanApi {
  FamilyPlanApi({required this.client});
  final QuestsHttpClient client;
  Future<dynamic> request(
    String token,
    String path, {
    String method = 'GET',
    Map<String, Object>? body,
    Map<String, String>? query,
    bool allowNotFound = false,
  }) => client.request(
    token,
    path,
    method: method,
    body: body,
    query: query,
    allowNotFound: allowNotFound,
  );
}
