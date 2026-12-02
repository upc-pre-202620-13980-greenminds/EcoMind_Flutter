import 'dart:convert';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:http/http.dart' as http;

// Shared transport for the Quests APIs. Session handling stays in the repositories.
class QuestsHttpClient {
  Future<dynamic> request(
    String accessToken,
    String path, {
    Map<String, String>? query,
    Map<String, Object>? body,
    bool allowNotFound = false,
  }) async {
    final uri = ApiConfig.uri('/api/v1$path', query);
    final headers = {'Authorization': 'Bearer $accessToken'};
    final response =
        await (body == null
                ? http.get(uri, headers: headers)
                : http.post(
                    uri,
                    headers: {...headers, 'Content-Type': 'application/json'},
                    body: jsonEncode(body),
                  ))
            .timeout(ApiConfig.timeout);
    if (allowNotFound && response.statusCode == 404) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }
    return response.bodyBytes.isEmpty
        ? null
        : jsonDecode(utf8.decode(response.bodyBytes));
  }
}
