enum UsersError {
  sessionExpired,
  forbidden,
  notFound,
  creatorNotParent,
  membershipConflict,
  familyFull,
  parentSelfRemoval,
  // Reasons the backend gives to refuse a friend request
  friendshipConflict,
  requestRejectedRecently,
  requestUnansweredRecently,
  requestExpired,
  requestAlreadyAnswered,
  requestToSelf,
  invitationCodeNotFound,
  invalidInvitationCode,
  friendshipInWaitingPeriod,
  connection,
  unknown,
}

class UsersException implements Exception {
  final UsersError error;

  const new(this.error);

  @override
  String toString() => 'UsersException($error)';
}
