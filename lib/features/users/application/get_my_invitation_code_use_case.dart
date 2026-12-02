import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class GetMyInvitationCodeUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<String?> execute() {
    return repository.getMyInvitationCode();
  }
}
