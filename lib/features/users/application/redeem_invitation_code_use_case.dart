import 'package:ecomind_parents/features/users/domain/friend_repository.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/invitation_code.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class RedeemInvitationCodeUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<Friendship> execute(String input) async {
    // The backend checks the same format; checking it here avoids a request
    final code = InvitationCode.normalize(input);
    if (!InvitationCode.isValid(code)) {
      throw const UsersException(UsersError.invalidInvitationCode);
    }
    return repository.sendRequestWithCode(code);
  }
}
