import 'package:ecomind_parents/features/iam/domain/social_role.dart';

// Profile of another user as a friend sees it: no gems and no edit options
class FriendProfile {
  final int userId;
  final String name;
  final SocialRole socialRole;
  final int streak;
  final int ecopoints;
  final String? avatarImageReference;
  // Id of the accepted friendship, needed to remove it; null when they are not friends
  final int? friendshipId;

  const new({
    required this.userId,
    required this.name,
    required this.socialRole,
    required this.streak,
    required this.ecopoints,
    required this.friendshipId,
    this.avatarImageReference,
  });
}
