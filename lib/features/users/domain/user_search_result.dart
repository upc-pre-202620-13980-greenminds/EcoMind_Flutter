import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';

// A user found by the search, with the action that applies to them
class UserSearchResult {
  final int userId;
  final String name;
  final SocialRole socialRole;
  final FriendRelation relation;

  const new({
    required this.userId,
    required this.name,
    required this.socialRole,
    required this.relation,
  });
}
