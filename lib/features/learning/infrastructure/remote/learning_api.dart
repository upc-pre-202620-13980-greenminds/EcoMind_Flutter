import 'dart:convert';
import 'dart:io';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:http/http.dart' as http;

class LearningApi {
  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
  };

  Future<dynamic> _request(
    String token,
    String path, {
    Map<String, String>? query,
    bool post = false,
    Duration? timeout,
  }) async {
    final uri = ApiConfig.uri('/api/v1/$path', query);
    final response =
        await (post
                ? http.post(uri, headers: _headers(token))
                : http.get(uri, headers: _headers(token)))
            .timeout(timeout ?? ApiConfig.timeout);
    if (response.statusCode != HttpStatus.ok)
      throw ApiException.fromResponse(response);
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<EducationalMaterial>> getMaterials(
    String token,
    LearningFilter filter, {
    Duration? timeout,
  }) async {
    final path = filter.recentOnly
        ? 'educational-materials/recent'
        : filter.favoritesOnly
        ? 'educational-materials/favorites'
        : 'educational-materials';
    final data = await _request(
      token,
      path,
      query: filter.recentOnly || filter.favoritesOnly
          ? null
          : filter.queryParameters,
      timeout: timeout,
    );
    return (data as List)
        .map(
          (item) => EducationalMaterial.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<EducationalMaterial> getMaterial(String token, int id) async =>
      EducationalMaterial.fromJson(
        await _request(
          token,
          'educational-materials/$id',
          timeout: const Duration(seconds: 15),
        ) as Map<String, dynamic>,
      );

  Future<bool> toggleFavorite(String token, int id) async =>
      (await _request(token, 'educational-materials/$id/favorite', post: true)
              as Map<String, dynamic>)['favorite']
          as bool;

  Future<TutorialProgress> tutorialProgress(String token) async =>
      TutorialProgress.fromJson(
        await _request(token, 'tutorials/progress') as Map<String, dynamic>,
      );
  Future<TutorialProgress> nextStep(String token) async =>
      TutorialProgress.fromJson(
        await _request(token, 'tutorials/progress/step', post: true)
            as Map<String, dynamic>,
      );
  Future<TutorialProgress> complete(String token) async =>
      TutorialProgress.fromJson(
        await _request(token, 'tutorials/progress/complete', post: true)
            as Map<String, dynamic>,
      );
}
