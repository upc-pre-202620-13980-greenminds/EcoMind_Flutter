import 'dart:convert';
import 'dart:io';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:http/http.dart' as http;

import 'gamification_progress_dto.dart';

class GamificationProgressApi {
  const GamificationProgressApi({
    required this.client,
    this.timeout = ApiConfig.timeout,
  });

  final http.Client client;
  final Duration timeout;

  Future<GamificationProgressDto> getMyProgress(String accessToken) async {
    final response = await client
        .get(
          ApiConfig.uri('/api/v1/gamification/me/progress'),
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Accept': 'application/json',
          },
        )
        .timeout(timeout);

    if (response.statusCode != HttpStatus.ok) {
      try {
        throw ApiException.fromResponse(response);
      } on TypeError {
        // Preserve the HTTP status if an upstream error has a different schema.
        throw ApiException(
          statusCode: response.statusCode,
          code: ApiException.unknownCode,
          message: '',
        );
      }
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid progress response');
    }
    return GamificationProgressDto.fromJson(body);
  }
}
