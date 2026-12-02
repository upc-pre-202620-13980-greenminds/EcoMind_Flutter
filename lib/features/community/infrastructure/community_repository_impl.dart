import 'dart:convert';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../domain/community.dart';
import '../domain/community_repository.dart';
import '../domain/event_participation.dart';
import '../domain/event_chat.dart';
import 'mappers/event_mapper.dart';
import '../domain/community_goal_repository.dart';
import '../domain/community_achievement.dart';
import '../domain/community_post.dart';
import '../domain/post_reactions.dart';
import '../domain/community_icon.dart';
import '../domain/new_topic_community.dart';
import 'mappers/community_mapper.dart';

class CommunityRepositoryImpl implements CommunityRepository {
  CommunityRepositoryImpl({required SessionRepository sessionRepository})
    : _sessions = sessionRepository;

  final SessionRepository _sessions;

  @override
  Future<bool> canCreateEvents() => canCreateTopicCommunity();

  @override
  Future<String> uploadEventImage(CommunityIcon image) =>
      uploadCommunityIcon(image);

  @override
  Future<CommunityEvent> createEvent(NewCommunityEvent event) async =>
      eventFromJson(
        await _request(
          '/Events',
          post: true,
          body: {
            'community_id': event.communityId,
            'name': event.name,
            'description': event.description.isEmpty ? null : event.description,
            'date': event.date,
            'start_time': event.startTime,
            'location': event.location.isEmpty ? null : event.location,
            'latitude': event.latitude,
            'longitude': event.longitude,
            'capacity': event.capacity,
            'image_url': event.imageUrl,
          },
        ) as Map<String, dynamic>,
      );

  @override
  Future<List<EventParticipation>> getEventParticipation({
    int? communityId,
  }) async {
    final data = await _request(
      communityId == null ? '/Events/Mine' : '/Events/Participation',
      query: communityId == null ? null : {'community_id': '$communityId'},
    );
    return (data as List)
        .map((item) => participationFromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> registerForEvent(int eventId, {int? familyId}) async {
    await _request(
      '/Events/$eventId/Registrations',
      post: true,
      body: {
        'registration_type': familyId == null ? 'INDIVIDUAL' : 'FAMILY',
        'family_id': ?familyId,
      },
    );
  }

  @override
  Future<void> leaveEvent(int eventId) async {
    await _request('/Events/$eventId/Registrations/me', delete: true);
  }

  @override
  Future<void> cancelEventGroup(int eventId, int registrationId) async {
    await _request(
      '/Events/$eventId/Registrations/$registrationId/cancel',
      patch: true,
    );
  }

  @override
  Future<void> deleteEvent(int eventId) async {
    await _request('/Events/$eventId', delete: true);
  }

  @override
  Future<EventChatPageData> getEventMessages(int eventId, int afterId) async {
    final json = await _request(
      '/Events/$eventId/Chat/Messages',
      query: {'after_id': '$afterId'},
    ) as Map<String, dynamic>;
    return EventChatPageData(
      authorId: (json['author_id'] as num).toInt(),
      expiresAt: DateTime.parse(json['expires_at'] as String).toUtc(),
      messages: (json['messages'] as List)
          .map((item) => _chatMessage(item as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<EventChatMessage> sendEventMessage(
    int eventId,
    String text,
    String clientId,
  ) async => _chatMessage(
    await _request(
      '/Events/$eventId/Chat/Messages',
      post: true,
      body: {'text': text, 'client_id': clientId},
    ) as Map<String, dynamic>,
  );

  EventChatMessage _chatMessage(Map<String, dynamic> json) => EventChatMessage(
    id: (json['id'] as num).toInt(),
    senderName: json['sender_name'] as String,
    senderId: (json['sender_id'] as num).toInt(),
    text: json['text'] as String,
    isMine: json['is_mine'] as bool,
  );

  @override
  Future<CommunityDirectory> getDirectory(String locality) async {
    final results = await Future.wait<Object?>([
      _request(
        '/Communities',
        query: {'type': 'local', if (locality.isNotEmpty) 'locality': locality},
      ),
      _request('/Memberships'),
    ], eagerError: true);

    return (
      communities: _parseCommunities(results[0]),
      membershipIds: _membershipIds(results[1]),
    );
  }

  @override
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
    final results = await Future.wait<Object?>([
      _request('/Communities', query: {'type': 'topic'}),
      _request('/Memberships'),
    ], eagerError: true);
    return (
      communities: _parseCommunities(results[0]),
      membershipIds: _membershipIds(results[1]),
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

  @override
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

  @override
  Future<void> join(int communityId) async {
    await _request('/Communities/$communityId/Memberships', post: true);
  }

  @override
  Future<void> leave(int communityId) async {
    await _request('/Communities/$communityId/Memberships', delete: true);
  }

  @override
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

  @override
  Future<CommunityGoal?> getGoal(int communityId) async {
    return (await getGoalPanel(communityId)).goal;
  }

  @override
  Future<CommunityGoalPanel> getGoalPanel(int communityId) async {
    final data = await _request(
      '/Community-goals/Panel',
      query: {'community_id': '$communityId'},
    ) as Map<String, dynamic>;

    final json = data['goal'] as Map<String, dynamic>?;
    return CommunityGoalPanel(
      goal: json == null
          ? null
          : CommunityGoal(
              id: (json['id'] as num).toInt(),
              communityId: (json['community_id'] as num).toInt(),
              topic: json['topic'] as String,
              title: json['title'] as String,
              progress: (json['progress'] as num).toInt(),
              target: (json['target'] as num).toInt(),
              participants: (json['participants'] as num).toInt(),
              status: json['status'] as String,
            ),
      canCreate: data['can_create'] as bool,
      joined: data['joined'] as bool,
      otherGoalActive: data['other_goal_active'] as bool,
      memberCount: (data['member_count'] as num).toInt(),
      targetPreview: (data['target_preview'] as num).toInt(),
    );
  }

  @override
  Future<void> createGoal(int communityId, CommunityGoalTopic topic) async {
    await _request(
      '/Community-goals',
      post: true,
      body: {'community_id': communityId, 'topic': topic.name},
    );
  }

  @override
  Future<void> joinGoal(int goalId) async {
    await _request('/Community-goals/$goalId/Participants', post: true);
  }

  @override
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

  @override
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

  @override
  Future<PostReactions> getPostReactions(int postId) async {
    final session = await _requireSession();
    final data = await _request(
      '/Posts/$postId/Reactions',
      requestSession: session,
    ) as List;
    await _checkReactionSession(session);
    final counts = <PostReactionType, int>{};
    PostReactionType? ownReaction;
    for (final item in data) {
      final json = item as Map<String, dynamic>;
      final type = PostReactionType.fromValue(json['reaction_type'] as String);
      counts[type] = (counts[type] ?? 0) + 1;
      if ((json['user_id'] as num).toInt() == session.accountId) {
        ownReaction = type;
      }
    }
    return PostReactions(counts: counts, ownReaction: ownReaction);
  }

  @override
  Future<void> setPostReaction(int postId, PostReactionType type) async {
    final session = await _requireSession();
    await _request(
      '/Post-Reactions',
      post: true,
      body: {'post_id': postId, 'reaction_type': type.value},
      requestSession: session,
    );
    await _checkReactionSession(session);
  }

  @override
  Future<void> removePostReaction(int postId) async {
    final session = await _requireSession();
    await _request(
      '/Posts/$postId/Reactions',
      delete: true,
      requestSession: session,
    );
    await _checkReactionSession(session);
  }

  Future<void> _checkReactionSession(Session expected) async {
    final current = await _requireSession();
    if (current.accountId != expected.accountId ||
        current.accessToken != expected.accessToken) {
      throw const ApiException(
        statusCode: 401,
        code: 'UNAUTHORIZED',
        message: '',
      );
    }
  }

  Future<dynamic> _request(
    String path, {
    Map<String, String>? query,
    bool post = false,
    bool delete = false,
    bool patch = false,
    Map<String, dynamic>? body,
    Session? requestSession,
  }) async {
    final session = requestSession ?? await _requireSession();

    final uri = ApiConfig.uri('/api/v1/Community$path', query);
    final headers = {
      'Authorization': 'Bearer ${session.accessToken}',
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
    };

    final response =
        await (delete
                ? http.delete(uri, headers: headers)
                : patch
                ? http.patch(uri, headers: headers)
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
