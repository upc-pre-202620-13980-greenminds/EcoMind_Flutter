import 'package:ecomind_parents/features/users/domain/user_search_result.dart';
import 'package:ecomind_parents/features/users/domain/friend_repository.dart';

class SearchUsersUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  Future<List<UserSearchResult>> execute(String query) {
    return repository.searchUsers(query);
  }
}
