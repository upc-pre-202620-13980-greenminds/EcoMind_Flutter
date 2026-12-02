import 'dart:convert';
import 'dart:io';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/friend_dto.dart';
import 'package:http/http.dart' as http;

// Routes of /api/v1/friend
class FriendApi {
  Map<String, String> _headers(String accessToken) => {
    'Authorization': 'Bearer $accessToken',
    'Content-Type': 'application/json',
  };

  // Read as UTF-8 so the messages of the backend are not broken
  dynamic _decode(http.Response response) {
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  // Requests that the user sent or received, in any state
  Future<List<FriendDto>> getFriendships(String accessToken, int userId) async {
    final http.Response response = await http
        .get(
          ApiConfig.uri('/api/v1/friend', {'user_id': '$userId'}),
          headers: _headers(accessToken),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode == HttpStatus.ok) {
      final List jsons = _decode(response);
      return jsons.map((e) => FriendDto.fromJson(e)).toList();
    }
    throw ApiException.fromResponse(response);
  }

  // Exactly one of the two is sent: the backend refuses a body with both
  Future<FriendDto> sendRequest(
    String accessToken, {
    int? receiverId,
    String? invitationCode,
  }) async {
    final body = receiverId != null
        ? {'receiverId': receiverId}
        : {'invitationCode': invitationCode};
    final http.Response response = await http
        .post(
          ApiConfig.uri('/api/v1/friend'),
          headers: _headers(accessToken),
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode == HttpStatus.created ||
        response.statusCode == HttpStatus.ok) {
      return FriendDto.fromJson(_decode(response));
    }
    throw ApiException.fromResponse(response);
  }

  // true accepts the request and false rejects it
  Future<FriendDto> respond(
    String accessToken,
    int friendshipId, {
    required bool accepted,
  }) async {
    final http.Response response = await http
        .put(
          ApiConfig.uri('/api/v1/friend/$friendshipId'),
          headers: _headers(accessToken),
          body: jsonEncode({'accepted': accepted}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode == HttpStatus.ok) {
      return FriendDto.fromJson(_decode(response));
    }
    throw ApiException.fromResponse(response);
  }

  Future<void> remove(String accessToken, int friendshipId) async {
    final http.Response response = await http
        .delete(
          ApiConfig.uri('/api/v1/friend/$friendshipId'),
          headers: _headers(accessToken),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != HttpStatus.noContent) {
      throw ApiException.fromResponse(response);
    }
  }
}
