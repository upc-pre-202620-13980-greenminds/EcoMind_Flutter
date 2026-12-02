import 'package:ecomind_parents/features/users/domain/friend_profile.dart';
import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class GetFriendProfileUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<FriendProfile> execute(int userId) {
    return repository.getFriendProfile(userId);
  }
}
