import 'package:ecomind_parents/features/iam/domain/social_role.dart';

// An accepted friend with the data of their profile, ready to be listed
class Friend {
  final int userId;
  final String name;
  final SocialRole socialRole;
  // Avatar equipped in Store; null shows the initials
  final String? avatarImageReference;

  const new({
    required this.userId,
    required this.name,
    required this.socialRole,
    this.avatarImageReference,
  });
}

class FriendsOverview {
  final List<Friend> friends;
  // Requests the user received and has not answered yet
  final int pendingRequests;

  const new({required this.friends, required this.pendingRequests});
}
