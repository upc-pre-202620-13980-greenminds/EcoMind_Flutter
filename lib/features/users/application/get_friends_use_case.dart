import 'package:ecomind_parents/features/users/domain/friend.dart';
import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class GetFriendsUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<FriendsOverview> execute() {
    return repository.getFriends();
  }
}
