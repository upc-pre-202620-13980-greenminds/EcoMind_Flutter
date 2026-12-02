import 'dart:convert';
import 'dart:io';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:http/http.dart' as http;

import '../remote/achievement_award_dto.dart';

class FamilyGroupAchievementsApi {
  FamilyGroupAchievementsApi({http.Client? client})
    : _get = client?.get ?? http.get;

  final Future<http.Response> Function(Uri, {Map<String, String>? headers})
  _get;

  static const _prefix = '/api/v1/gamification';
  static const _pageSize = 100;
  static const scope = 'FAMILY';

  Future<List<AchievementAwardDto>> getAwards(String token, int familyId) =>
      _readPages(
        '$_prefix/families/$familyId/achievements',
        token,
        AchievementAwardDto.fromJson,
      );

  Future<List<FamilyAchievementDefinitionDto>> getCatalog(String token) =>
      _readPages(
        '$_prefix/achievements',
        token,
        FamilyAchievementDefinitionDto.fromJson,
        query: const {'scope': scope},
      );

  Future<List<T>> _readPages<T>(
    String path,
    String token,
    T Function(Map<String, dynamic>) parse, {
    Map<String, String> query = const {},
  }) async {
    final results = <T>[];
    for (var page = 0; ; page++) {
      final response = await _get(
        ApiConfig.uri(path, {...query, 'page': '$page', 'size': '$_pageSize'}),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(ApiConfig.timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw ApiException.fromResponse(response);
      }

      final rows = jsonDecode(utf8.decode(response.bodyBytes)) as List;
      results.addAll(rows.map((row) => parse(row as Map<String, dynamic>)));
      if (rows.length < _pageSize) return results;
    }
  }
}

class FamilyAchievementDefinitionDto {
  const FamilyAchievementDefinitionDto({
    required this.id,
    required this.name,
    required this.scope,
    required this.active,
    this.description,
  });

  factory FamilyAchievementDefinitionDto.fromJson(Map<String, dynamic> json) {
    return FamilyAchievementDefinitionDto(
      id: json['id'] as String,
      name: json['name'] as String,
      scope: json['scope'] as String,
      active: json['active'] == true,
      description: json['description'] as String?,
    );
  }

  final String id;
  final String name;
  final String scope;
  final bool active;
  final String? description;
}
