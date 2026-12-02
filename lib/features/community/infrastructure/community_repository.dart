import 'dart:convert';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../domain/community.dart';
import '../domain/community_achievement.dart';
import '../domain/community_post.dart';
import '../domain/community_directory_repository.dart';
import '../domain/community_icon.dart';
import '../domain/new_topic_community.dart';
import 'mappers/community_mapper.dart';

class CommunityRepository implements CommunityDirectoryRepository {
  CommunityRepository({required SessionRepository sessionRepository})
    : _sessions = sessionRepository;

  final SessionRepository _sessions;

  Future<CommunityDirectory> getDirectory(String locality) async {
    final (communities, memberships) = await (
      _request(
        '/Communities',
        query: {'type': 'local', if (locality.isNotEmpty) 'locality': locality},
      ),
      _request('/Memberships'),
    ).wait;

    return (
      communities: _parseCommunities(communities),
      membershipIds: _membershipIds(memberships),
    );
  }

  Future<List<Community>> getMyCommunities() async {
    final memberships = _membershipIds(await _request('/Memberships'));
    if (memberships.isEmpty) return const [];
    final communities = _parseCommunities(await _request('/Communities'));
    return communities.where((item) => memberships.contains(item.id)).toList();
  }

  Set<int> _membershipIds(Object? payload) => (payload as List)
      .map((item) => (item['community_id'] as num).toInt())
      .toSet();

  List<Community> _parseCommunities(Object? payload) =>
      (payload as List).map((item) {
        final json = item as Map<String, dynamic>;
        return communityFromJson(json);
      }).toList();

  @override
  Future<CommunityDirectory> getTopicDirectory() async {
    final (communities, memberships) = await (
      _request('/Communities', query: {'type': 'topic'}),
      _request('/Memberships'),
    ).wait;
    return (
      communities: _parseCommunities(communities),
      membershipIds: _membershipIds(memberships),
    );
  }

  @override
  Future<bool> canCreateTopicCommunity() async {
    final session = await _requireSession();
    final response = await http
        .get(
          ApiConfig.uri('/api/v1/user/${session.accountId}'),
          headers: {'Authorization': 'Bearer ${session.accessToken}'},
        )
        .timeout(ApiConfig.timeout);
    final json = _decode(response) as Map<String, dynamic>;
    return (json['socialRole'] as String?)?.toUpperCase() == 'PARENT';
  }

  Future<String?> getCommunityCreatorName(int accountId) async {
    final session = await _requireSession();
    final response = await http
        .get(
          ApiConfig.uri('/api/v1/user/$accountId'),
          headers: {
            'Authorization': 'Bearer ${session.accessToken}',
            'Accept': 'application/json',
          },
        )
        .timeout(ApiConfig.timeout);
    final json = _decode(response) as Map<String, dynamic>;
    final name = (json['name'] as String?)?.trim();
    return name == null || name.isEmpty ? null : name;
  }

  @override
  Future<Community> createTopicCommunity(NewTopicCommunity community) async {
    final json = await _request(
      '/Communities/Topics',
      post: true,
      body: {
        'name': community.name,
        'description': community.description,
        'topic': community.topic,
        'member_limit': community.memberLimit,
        'icon_url': community.iconUrl,
      },
    );
    return communityFromJson(json as Map<String, dynamic>);
  }

  @override
  Future<String> uploadCommunityIcon(CommunityIcon icon) async {
    final session = await _requireSession();
    final request =
        http.MultipartRequest(
            'POST',
            ApiConfig.uri('/api/v1/Community/Events/Images'),
          )
          ..headers.addAll({
            'Authorization': 'Bearer ${session.accessToken}',
            'Accept': 'application/json',
          })
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              icon.bytes,
              filename: icon.filename,
              contentType: MediaType('image', icon.subtype),
            ),
          );
    final client = http.Client();
    try {
      final response = await (() async {
        final stream = await client.send(request);
        return http.Response.fromStream(stream);
      })().timeout(ApiConfig.timeout);
      final json = _decode(response) as Map<String, dynamic>;
      final url = json['image_url'] as String;
      if (url.trim().isEmpty) {
        throw const FormatException('No se recibió la imagen.');
      }
      return url;
    } finally {
      client.close();
    }
  }

  Future<void> join(int communityId) async {
    await _request('/Communities/$communityId/Memberships', post: true);
  }

  Future<void> leave(int communityId) async {
    await _request('/Communities/$communityId/Memberships', delete: true);
  }

  Future<List<CommunityEvent>> getEvents(int communityId) async {
    final data = await _request(
      '/Events',
      query: {'community_id': '$communityId'},
    );

    return (data as List).map((item) {
      final json = item as Map<String, dynamic>;
      return CommunityEvent(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        location: json['location'] as String? ?? '',
        availablePlaces: (json['capacity'] as num?)?.toInt() ?? 0,
        imageUrl: json['image_url'] as String?,
      );
    }).toList();
  }

  Future<CommunityGoal?> getGoal(int communityId) async {
    final data = await _request(
      '/Community-goals/Panel',
      query: {'community_id': '$communityId'},
    ) as Map<String, dynamic>;

    final json = data['goal'] as Map<String, dynamic>?;
    if (json == null) return null;

    return CommunityGoal(
      title: json['title'] as String,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      target: (json['target'] as num?)?.toInt() ?? 0,
    );
  }

  Future<List<CommunityAchievement>> getAchievements(int communityId) async {
    final data = await _request(
      '/Achievements',
      query: {'community_id': '$communityId'},
    );
    return (data as List).map((item) {
      final json = item as Map<String, dynamic>;
      return CommunityAchievement(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String,
        description: json['description'] as String?,
      );
    }).toList();
  }

  Future<List<CommunityPost>> getPosts(int communityId) async {
    final data = await _request(
      '/Posts',
      query: {'community_id': '$communityId'},
    );
    final items = (data as List).cast<Map<String, dynamic>>();
    final authorIds = items
        .map((json) => (json['author_id'] as num?)?.toInt())
        .whereType<int>()
        .toSet();
    final authors = <int, String?>{};
    await Future.wait(
      authorIds.map((id) async {
        try {
          authors[id] = await getCommunityCreatorName(id);
        } catch (_) {
          authors[id] = null;
        }
      }),
    );
    final posts = items.map((json) {
      return CommunityPost(
        id: (json['id'] as num).toInt(),
        content: json['content'] as String? ?? '',
        likes: (json['likes'] as num?)?.toInt() ?? 0,
        authorId: (json['author_id'] as num?)?.toInt(),
        authorName: authors[(json['author_id'] as num?)?.toInt()],
        imageUrl: json['image_url'] as String?,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      );
    }).toList();
    posts.sort((a, b) {
      final byDate = (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0));
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    return posts;
  }

  Future<dynamic> _request(
    String path, {
    Map<String, String>? query,
    bool post = false,
    bool delete = false,
    Map<String, dynamic>? body,
  }) async {
    final session = await _requireSession();

    final uri = ApiConfig.uri('/api/v1/Community$path', query);
    final headers = {
      'Authorization': 'Bearer ${session.accessToken}',
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
    };

    final response =
        await (delete
                ? http.delete(uri, headers: headers)
                : post
                ? http.post(
                    uri,
                    headers: headers,
                    body: body == null ? null : jsonEncode(body),
                  )
                : http.get(uri, headers: headers))
            .timeout(ApiConfig.timeout);

    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final body = utf8.decode(response.bodyBytes);
    return body.trim().isEmpty ? null : jsonDecode(body);
  }

  Future<Session> _requireSession() async {
    final session = await _sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw const ApiException(
        statusCode: 401,
        code: 'UNAUTHORIZED',
        message: '',
      );
    }
    return session;
  }
}
