import 'dart:io';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/community/domain/community.dart';
import 'package:ecomind_parents/features/community/infrastructure/community_repository.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../domain/achievement_share.dart';
import '../domain/users_exception.dart';
import 'local/achievement_share_dao.dart';
import 'remote/gamification_api.dart';
import 'users_request_guard.dart';

class AchievementShareRepositoryImpl implements AchievementShareRepository {
  const AchievementShareRepositoryImpl({
    required this.sessions,
    required this.communities,
    required this.api,
    required this.dao,
  });

  final SessionRepository sessions;
  final CommunityRepository communities;
  final GamificationApi api;
  final AchievementShareDao dao;

  @override
  Future<AchievementShareOptions> load(String awardId) =>
      guardUsersRequest(sessions, (session) async {
        final request = await dao.find(session.accountId, awardId);
        final share = request == null ? null : await _read(session, request);
        final destinations = share == null
            ? await communities.getMyCommunities()
            : const <Community>[];
        await _checkSession(session);
        return (communities: destinations, draft: request, share: share);
      });

  @override
  Future<AchievementShare> submit(
    String awardId,
    int communityId,
  ) => guardUsersRequest(sessions, (session) async {
    final request = await dao.getOrCreate(
      session.accountId,
      awardId,
      communityId,
    );
    if (request.communityId != communityId) {
      throw const UsersException(UsersError.forbidden);
    }
    final existing = await _read(session, request);
    if (existing != null) {
      await _checkSession(session);
      return existing;
    }
    await _checkSession(session);
    try {
      final data = await api.requestShare(
        session.accessToken,
        requestId: request.requestId,
        awardId: request.awardId,
        communityId: request.communityId,
      );
      await _checkSession(session);
      return _parse(session, request, data);
    } on ApiException catch (error) {
      // Only discard a draft after a definite rejection and a 404 for its UUID.
      if (const {400, 403, 404, 422}.contains(error.statusCode)) {
        final previous = await _read(session, request);
        await _checkSession(session);
        if (previous != null) return previous;
        await dao.discard(session.accountId, request);
      }
      rethrow;
    }
  });

  Future<AchievementShare?> _read(
    Session session,
    AchievementShareRequest request,
  ) async {
    try {
      final data = await api.getShare(session.accessToken, request.requestId);
      return _parse(session, request, data);
    } on ApiException catch (error) {
      if (error.statusCode == HttpStatus.notFound) return null;
      rethrow;
    }
  }

  AchievementShare _parse(
    Session session,
    AchievementShareRequest request,
    Map<String, dynamic> data,
  ) {
    if (data['requestId'] != request.requestId ||
        data['awardId'] != request.awardId ||
        data['communityId'] != request.communityId ||
        data['requestedBy'] != session.accountId) {
      throw const FormatException('Unexpected achievement share response');
    }
    return AchievementShare(
      request: request,
      status: data['status'] as String,
      publicationId: data['publicationId'] as int?,
    );
  }

  Future<void> _checkSession(Session original) async {
    final active = await sessions.getSession();
    if (active == null ||
        active.accountId != original.accountId ||
        active.accessToken != original.accessToken ||
        active.isExpired(DateTime.now())) {
      throw const UsersException(UsersError.sessionExpired);
    }
  }
}
