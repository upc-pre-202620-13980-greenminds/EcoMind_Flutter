import 'dart:io';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/users/domain/friend.dart';
import 'package:ecomind_parents/features/users/domain/friend_profile.dart';
import 'package:ecomind_parents/features/users/domain/friend_repository.dart';
import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/user_search_result.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/infrastructure/mappers/friend_mapper.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/friend_api.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/user_api.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/user_profile_dto.dart';
import 'package:ecomind_parents/features/users/infrastructure/users_request_guard.dart';

class FriendRepositoryImpl implements FriendRepository {
  final FriendApi friendApi;
  final UserApi userApi;
  final SessionRepository sessionRepository;

  const new({
    required this.friendApi,
    required this.userApi,
    required this.sessionRepository,
  });

  @override
  Future<FriendsOverview> getFriends() {
    return guardUsersRequest(sessionRepository, (session) async {
      final me = session.accountId;
      final friendships = await _friendships(session);

      // GET /user does not send the avatar, so each friend is read with GET /user/{id}.
      // A friend whose profile cannot be read is left out instead of failing the list.
      final friendIds = friendships
          .where((f) => f.status == FriendshipStatus.accepted)
          .map((f) => f.otherUserId(me))
          .toSet();
      final profiles = await Future.wait(
        friendIds.map((id) => _profileOrNull(session.accessToken, id)),
      );
      final friends = profiles
          .whereType<UserProfileDto>()
          .map(
            (profile) => Friend(
              userId: profile.id,
              name: profile.name,
              socialRole: _roleOf(profile),
              avatarImageReference: profile.avatarImageReference,
            ),
          )
          .toList();
      friends.sort((a, b) => a.name.compareTo(b.name));

      final now = DateTime.now();
      final pendingRequests = friendships
          .where(
            (f) =>
                f.receiverId == me &&
                f.status == FriendshipStatus.pending &&
                !f.isExpired(now),
          )
          .length;

      return FriendsOverview(
        friends: friends,
        pendingRequests: pendingRequests,
      );
    });
  }

  @override
  Future<List<UserSearchResult>> searchUsers(String query) {
    return guardUsersRequest(sessionRepository, (session) async {
      final me = session.accountId;
      final profiles = await userApi.getUsers(session.accessToken);
      final friendships = await _friendships(session);

      final now = DateTime.now();
      final relations = {
        for (final f in friendships) f.otherUserId(me): f.relationFor(me, now),
      };

      // An empty query lists every user, as the design shows before typing
      final text = query.trim().toLowerCase();
      return profiles
          .where((profile) => profile.id != me)
          .where(
            (profile) =>
                text.isEmpty || profile.name.toLowerCase().contains(text),
          )
          .map(
            (profile) => UserSearchResult(
              userId: profile.id,
              name: profile.name,
              socialRole: _roleOf(profile),
              relation: relations[profile.id] ?? FriendRelation.none,
            ),
          )
          .toList();
    });
  }

  @override
  Future<FriendRequests> getRequests() {
    return guardUsersRequest(sessionRepository, (session) async {
      final me = session.accountId;
      final friendships = await _friendships(session);
      // One request for every profile instead of one per friendship
      final profiles = await _profilesById(session.accessToken);

      final now = DateTime.now();
      final received = <FriendRequest>[];
      final sent = <FriendRequest>[];
      for (final friendship in friendships) {
        final profile = profiles[friendship.otherUserId(me)];
        if (profile == null) {
          continue;
        }
        final request = FriendRequest(
          friendshipId: friendship.id,
          userId: profile.id,
          name: profile.name,
          socialRole: _roleOf(profile),
          status: friendship.status,
        );
        // An expired request can no longer be answered, so it leaves "Received"
        if (friendship.receiverId == me &&
            friendship.status == FriendshipStatus.pending &&
            !friendship.isExpired(now)) {
          received.add(request);
        } else if (friendship.requesterId == me &&
            friendship.status != FriendshipStatus.accepted) {
          sent.add(request);
        }
      }
      return FriendRequests(received: received, sent: sent);
    });
  }

  @override
  Future<InvitationDetails> getInvitation(int friendshipId) {
    return guardUsersRequest(sessionRepository, (session) async {
      final me = session.accountId;
      // There is no route for a single request, so it is looked for in the list
      final friendships = await _friendships(session);
      final matches = friendships.where((f) => f.id == friendshipId);
      if (matches.isEmpty) {
        throw const UsersException(UsersError.notFound);
      }
      final friendship = matches.first;
      final friend = await userApi.getUser(
        session.accessToken,
        friendship.otherUserId(me),
      );
      return InvitationDetails(
        friendshipId: friendship.id,
        name: friend.name,
        socialRole: _roleOf(friend),
        status: friendship.invitationStatus(DateTime.now()),
      );
    });
  }

  @override
  Future<FriendProfile> getFriendProfile(int userId) {
    return guardUsersRequest(sessionRepository, (session) async {
      final me = session.accountId;
      final profile = await userApi.getUser(session.accessToken, userId);
      // Only an accepted request between the two makes them friends
      final friendships = await _friendships(session);
      final accepted = friendships.where(
        (f) =>
            f.otherUserId(me) == userId &&
            f.status == FriendshipStatus.accepted,
      );
      return FriendProfile(
        userId: profile.id,
        name: profile.name,
        socialRole: _roleOf(profile),
        streak: profile.streak,
        ecopoints: profile.ecopoints,
        avatarImageReference: profile.avatarImageReference,
        friendshipId: accepted.isEmpty ? null : accepted.first.id,
      );
    });
  }

  @override
  Future<String?> getMyInvitationCode() {
    return guardUsersRequest(sessionRepository, (session) async {
      final profile = await userApi.getUser(
        session.accessToken,
        session.accountId,
      );
      return profile.invitationCode;
    });
  }

  @override
  Future<Friendship> sendRequest(int receiverId) {
    return guardUsersRequest(sessionRepository, (session) async {
      final dto = await friendApi.sendRequest(
        session.accessToken,
        receiverId: receiverId,
      );
      return dto.toDomain();
    });
  }

  @override
  Future<Friendship> sendRequestWithCode(String invitationCode) {
    return guardUsersRequest(sessionRepository, (session) async {
      final dto = await friendApi.sendRequest(
        session.accessToken,
        invitationCode: invitationCode,
      );
      return dto.toDomain();
    });
  }

  @override
  Future<Friendship> respond(int friendshipId, {required bool accepted}) {
    return guardUsersRequest(sessionRepository, (session) async {
      final dto = await friendApi.respond(
        session.accessToken,
        friendshipId,
        accepted: accepted,
      );
      return dto.toDomain();
    });
  }

  @override
  Future<void> remove(int friendshipId) {
    return guardUsersRequest(sessionRepository, (session) {
      return friendApi.remove(session.accessToken, friendshipId);
    });
  }

  Future<List<Friendship>> _friendships(Session session) async {
    final dtos = await friendApi.getFriendships(
      session.accessToken,
      session.accountId,
    );
    return dtos.map((dto) => dto.toDomain()).toList();
  }

  Future<Map<int, UserProfileDto>> _profilesById(String token) async {
    final profiles = await userApi.getUsers(token);
    return {for (final profile in profiles) profile.id: profile};
  }

  Future<UserProfileDto?> _profileOrNull(String token, int id) async {
    try {
      return await userApi.getUser(token, id);
    } on ApiException catch (e) {
      // Only a missing profile is skipped; any other error fails the list
      if (e.statusCode == HttpStatus.notFound) {
        return null;
      }
      rethrow;
    }
  }

  SocialRole _roleOf(UserProfileDto profile) {
    return profile.socialRole == 'PARENT'
        ? SocialRole.parent
        : SocialRole.student;
  }
}
