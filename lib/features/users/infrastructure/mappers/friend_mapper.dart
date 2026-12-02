import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/friend_dto.dart';

extension FriendDtoMapper on FriendDto {
  Friendship toDomain() {
    final sentAt = createdAt;
    return Friendship(
      id: id,
      requesterId: requesterId,
      receiverId: receiverId,
      status: switch (status) {
        'ACCEPTED' => FriendshipStatus.accepted,
        'REJECTED' => FriendshipStatus.rejected,
        _ => FriendshipStatus.pending,
      },
      createdAt: sentAt == null ? null : DateTime.tryParse(sentAt),
    );
  }
}
