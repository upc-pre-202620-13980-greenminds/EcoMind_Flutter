import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class FriendRequestsState {
  const new({
    this.requests,
    this.isLoading = false,
    this.errorMessage,
    this.answeringId,
    this.errorFriendshipId,
    this.rowError,
  });

  // Null until the first load ends
  final FriendRequests? requests;
  final bool isLoading;
  // The list could not be loaded
  final UsersError? errorMessage;
  // Request being accepted or declined
  final int? answeringId;
  // Request whose answer failed, with the reason shown under it
  final int? errorFriendshipId;
  final UsersError? rowError;

  // The errors and the request being answered are not kept by copyWith
  FriendRequestsState copyWith({
    FriendRequests? requests,
    bool? isLoading,
    UsersError? errorMessage,
    int? answeringId,
    int? errorFriendshipId,
    UsersError? rowError,
  }) {
    return FriendRequestsState(
      requests: requests ?? this.requests,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      answeringId: answeringId,
      errorFriendshipId: errorFriendshipId,
      rowError: rowError,
    );
  }
}
