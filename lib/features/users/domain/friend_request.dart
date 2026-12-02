import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';

// A friend request with the name of the other user, ready to be listed
class FriendRequest {
  final int friendshipId;
  final int userId;
  final String name;
  final SocialRole socialRole;
  final FriendshipStatus status;

  const new({
    required this.friendshipId,
    required this.userId,
    required this.name,
    required this.socialRole,
    required this.status,
  });
}

class FriendRequests {
  // Pending requests the user has to answer
  final List<FriendRequest> received;
  // Requests the user sent that are pending or were declined
  final List<FriendRequest> sent;

  const new({required this.received, required this.sent});
}

// A request the user sent, with the name of the friend and its state
class InvitationDetails {
  final int friendshipId;
  final String name;
  final SocialRole socialRole;
  final InvitationStatus status;

  const new({
    required this.friendshipId,
    required this.name,
    required this.socialRole,
    required this.status,
  });
}

// Result of inviting several users at once: some requests may fail while
// the others are sent
class InvitationResult {
  final List<Friendship> sent;
  final List<int> failedUserIds;
  final Object? firstError;

  const new({required this.sent, required this.failedUserIds, this.firstError});
}
