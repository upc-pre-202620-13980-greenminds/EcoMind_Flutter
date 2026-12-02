import 'dart:convert';
import 'dart:io';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/achievement_award_dto.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/achievement_dto.dart';
import 'package:http/http.dart' as http;

class GamificationApi {
  static const pageSize = 100;
  static const _basePath = '/api/v1/gamification';

  // The newest awards come first; 100 is the largest page the backend allows
  Future<List<AchievementAwardDto>> getFamilyAchievements(
    String accessToken,
    int familyId,
  ) async {
    final json = await _get('/families/$familyId/achievements', accessToken, {
      'page': '0',
      'size': '$pageSize',
    }) as List<dynamic>;
    return json.map((item) => AchievementAwardDto.fromJson(item)).toList();
  }

  Future<List<AchievementAwardDto>> getCommunityAchievements(
    String accessToken,
    int communityId, {
    required int page,
  }) async {
    final json = await _get(
      '/communities/$communityId/achievements',
      accessToken,
      {'page': '$page', 'size': '$pageSize'},
    ) as List<dynamic>;
    return json.map((item) => AchievementAwardDto.fromJson(item)).toList();
  }

  // Awards of the user of the token
  Future<List<AchievementAwardDto>> getMyAchievements(
    String accessToken, {
    int page = 0,
    int size = pageSize,
  }) async {
    final json = await _get('/me/achievements', accessToken, {
      'page': '$page',
      'size': '$size',
    }) as List<dynamic>;
    return json.map((item) => AchievementAwardDto.fromJson(item)).toList();
  }

  Future<List<AchievementDto>> getAchievementCatalog(
    String accessToken, {
    int page = 0,
    int size = pageSize,
    String? scope,
  }) async {
    final json = await _get('/achievements', accessToken, {
      'page': '$page',
      'size': '$size',
      'scope': ?scope,
    }) as List<dynamic>;
    return json.map((item) => AchievementDto.fromJson(item)).toList();
  }

  Future<AchievementDto> getAchievement(
    String accessToken,
    String achievementId,
  ) async {
    final json = await _get(
      '/achievements/$achievementId',
      accessToken,
    ) as Map<String, dynamic>;
    return AchievementDto.fromJson(json);
  }

  Future<Map<String, dynamic>> getShare(String token, String requestId) async =>
      await _get('/achievement-shares/$requestId', token)
          as Map<String, dynamic>;

  Future<Map<String, dynamic>> requestShare(
    String token, {
    required String requestId,
    required String awardId,
    required int communityId,
  }) async {
    final response = await http
        .post(
          ApiConfig.uri('$_basePath/achievement-shares'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'requestId': requestId,
            'awardId': awardId,
            'communityId': communityId,
          }),
        )
        .timeout(ApiConfig.timeout);
    if (response.statusCode != HttpStatus.accepted) {
      throw ApiException.fromResponse(response);
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<Object?> _get(
    String path,
    String accessToken, [
    Map<String, String>? query,
  ]) async {
    final http.Response response = await http
        .get(
          ApiConfig.uri('$_basePath$path', query),
          headers: {'Authorization': 'Bearer $accessToken'},
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode == HttpStatus.ok) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw ApiException.fromResponse(response);
  }
}
