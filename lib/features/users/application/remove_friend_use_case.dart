import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class RemoveFriendUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<void> execute(int friendshipId) {
    return repository.remove(friendshipId);
  }
}
