import 'package:ecomind_parents/features/users/domain/friend_repository.dart';
import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';

class SendInvitationsUseCase {
  final FriendRepository repository;

  const new({required this.repository});

  // The backend takes one receiver per request, so one request is sent for each user
  Future<InvitationResult> execute(List<int> receiverIds) async {
    final sent = <Friendship>[];
    final failed = <int>[];
    Object? firstError;

    for (final receiverId in receiverIds) {
      // A failed request does not stop the others
      try {
        sent.add(await repository.sendRequest(receiverId));
      } on Exception catch (e) {
        failed.add(receiverId);
        firstError ??= e;
      }
    }
    return InvitationResult(
      sent: sent,
      failedUserIds: failed,
      firstError: firstError,
    );
  }
}
