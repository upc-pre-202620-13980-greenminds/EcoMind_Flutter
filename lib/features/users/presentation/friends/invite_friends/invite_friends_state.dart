import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class InviteFriendsState {
  const new({
    this.code = '',
    this.isSending = false,
    this.codeError,
    this.sentFriendshipId,
  });

  // Code typed in "Have a code?"
  final String code;
  final bool isSending;
  // Reason of the backend (or of the format check) shown under the field
  final UsersError? codeError;
  // Request created with the code; the screen opens its status
  final int? sentFriendshipId;

  // The error is not kept by copyWith: a new change clears it
  InviteFriendsState copyWith({
    String? code,
    bool? isSending,
    UsersError? codeError,
    int? sentFriendshipId,
  }) {
    return InviteFriendsState(
      code: code ?? this.code,
      isSending: isSending ?? this.isSending,
      codeError: codeError,
      sentFriendshipId: sentFriendshipId ?? this.sentFriendshipId,
    );
  }
}
