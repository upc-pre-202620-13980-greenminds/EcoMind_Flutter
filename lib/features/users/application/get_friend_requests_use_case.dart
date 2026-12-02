import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class GetFriendRequestsUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<FriendRequests> execute() {
    return repository.getRequests();
  }
}
