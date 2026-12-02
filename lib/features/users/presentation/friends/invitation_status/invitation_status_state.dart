import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class InvitationStatusState {
  const new({this.invitation, this.isLoading = false, this.errorMessage});

  // Null until the first load ends
  final InvitationDetails? invitation;
  final bool isLoading;
  final UsersError? errorMessage;

  // The error is not kept by copyWith: a new change clears it
  InvitationStatusState copyWith({
    InvitationDetails? invitation,
    bool? isLoading,
    UsersError? errorMessage,
  }) {
    return InvitationStatusState(
      invitation: invitation ?? this.invitation,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}
