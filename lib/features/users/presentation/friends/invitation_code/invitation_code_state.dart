import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class InvitationCodeState {
  const new({
    this.code,
    this.isLoading = false,
    this.errorMessage,
    this.isCopied = false,
  });

  // Code of the signed-in user, without the space
  final String? code;
  final bool isLoading;
  final UsersError? errorMessage;
  // Shows "Invitation copied" under the code
  final bool isCopied;

  // The error is not kept by copyWith: a new change clears it
  InvitationCodeState copyWith({
    String? code,
    bool? isLoading,
    UsersError? errorMessage,
    bool? isCopied,
  }) {
    return InvitationCodeState(
      code: code ?? this.code,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isCopied: isCopied ?? this.isCopied,
    );
  }
}
