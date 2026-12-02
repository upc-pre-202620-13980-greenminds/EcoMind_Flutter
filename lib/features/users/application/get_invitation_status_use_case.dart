import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class GetInvitationStatusUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<InvitationDetails> execute(int friendshipId) {
    return repository.getInvitation(friendshipId);
  }
}
