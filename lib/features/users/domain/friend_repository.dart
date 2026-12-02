import 'package:ecomind_parents/features/users/domain/friend.dart';
import 'package:ecomind_parents/features/users/domain/friend_profile.dart';
import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/user_search_result.dart';

// Every method works for the user who is signed in and throws a
// UsersException when the request fails
abstract class FriendRepository {
  Future<FriendsOverview> getFriends();

  // The backend has no search route, so the profiles are filtered by name here
  Future<List<UserSearchResult>> searchUsers(String query);

  Future<FriendRequests> getRequests();

  Future<InvitationDetails> getInvitation(int friendshipId);

  Future<FriendProfile> getFriendProfile(int userId);

  // Null when the backend does not send the code of the profile
  Future<String?> getMyInvitationCode();

  Future<Friendship> sendRequest(int receiverId);

  Future<Friendship> sendRequestWithCode(String invitationCode);

  Future<Friendship> respond(int friendshipId, {required bool accepted});

  Future<void> remove(int friendshipId);
}
