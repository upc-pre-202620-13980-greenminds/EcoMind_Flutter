import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class RespondFriendRequestUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<Friendship> execute(int friendshipId, {required bool accepted}) {
    return repository.respond(friendshipId, accepted: accepted);
  }
}
