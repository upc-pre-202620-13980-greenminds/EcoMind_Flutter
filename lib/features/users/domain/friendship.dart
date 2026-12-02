enum FriendshipStatus { pending, accepted, rejected }

// How another user is related to the signed-in one; decides the action shown in the search
enum FriendRelation { none, requestSent, requestReceived, friends }

// State of a request the user sent, shown in the invitation status screen
enum InvitationStatus { awaiting, noResponse, joined, declined }

// Friend request between two users, as the backend stores it
class Friendship {
  // Same rule as the backend: an unanswered request expires after 48 hours
  static const Duration responseDeadline = Duration(hours: 48);

  final int id;
  final int requesterId;
  final int receiverId;
  final FriendshipStatus status;
  final DateTime? createdAt;

  const new({
    required this.id,
    required this.requesterId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
  });

  // The other person of the request, seen from the given user
  int otherUserId(int userId) =>
      requesterId == userId ? receiverId : requesterId;

  bool isExpired(DateTime now) {
    final sentAt = createdAt;
    if (sentAt == null || status != FriendshipStatus.pending) {
      return false;
    }
    return !now.isBefore(sentAt.add(responseDeadline));
  }

  // A rejected or expired request counts as no relation: the backend decides
  // whether a new one can already be sent
  FriendRelation relationFor(int userId, DateTime now) {
    if (status == FriendshipStatus.accepted) {
      return FriendRelation.friends;
    }
    if (status == FriendshipStatus.rejected || isExpired(now)) {
      return FriendRelation.none;
    }
    return requesterId == userId
        ? FriendRelation.requestSent
        : FriendRelation.requestReceived;
  }

  InvitationStatus invitationStatus(DateTime now) {
    if (status == FriendshipStatus.accepted) {
      return InvitationStatus.joined;
    }
    if (status == FriendshipStatus.rejected) {
      return InvitationStatus.declined;
    }
    return isExpired(now)
        ? InvitationStatus.noResponse
        : InvitationStatus.awaiting;
  }
}
