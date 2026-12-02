import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class SendFriendRequestUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<Friendship> execute(int receiverId) {
    return repository.sendRequest(receiverId);
  }
}
