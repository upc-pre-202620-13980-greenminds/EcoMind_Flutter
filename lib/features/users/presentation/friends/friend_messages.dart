import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';

// Text shown when a friend request cannot be sent, answered or removed;
// used by every friends screen
extension FriendErrorText on UsersError {
  String friendText(AppLocalizations l10n) {
    return switch (this) {
      UsersError.friendshipConflict => l10n.friendErrorAlreadyExists,
      UsersError.requestRejectedRecently => l10n.friendRequestsRetryNotice,
      UsersError.requestUnansweredRecently =>
        l10n.friendErrorUnansweredRecently,
      UsersError.requestExpired => l10n.friendErrorExpired,
      UsersError.requestAlreadyAnswered => l10n.friendErrorAlreadyAnswered,
      UsersError.requestToSelf => l10n.friendErrorOwnCode,
      UsersError.invitationCodeNotFound => l10n.friendErrorCodeNotFound,
      UsersError.invalidInvitationCode => l10n.friendErrorCodeInvalid,
      UsersError.friendshipInWaitingPeriod => l10n.friendErrorWaitingPeriod,
      UsersError.forbidden => l10n.friendErrorForbidden,
      UsersError.connection => l10n.errorConnection,
      _ => l10n.friendErrorFailed,
    };
  }
}

extension SocialRoleText on SocialRole {
  String text(AppLocalizations l10n) {
    return this == SocialRole.parent ? l10n.roleParent : l10n.roleStudent;
  }
}
