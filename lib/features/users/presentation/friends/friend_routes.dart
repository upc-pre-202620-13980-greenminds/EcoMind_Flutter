import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/users/presentation/friends/choose_contacts/choose_contacts_page.dart';
import 'package:ecomind_parents/features/users/presentation/friends/choose_contacts/choose_contacts_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_requests/friend_requests_page.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_requests/friend_requests_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invitation_code/invitation_code_page.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invitation_code/invitation_code_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invitation_status/invitation_status_page.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invitation_status/invitation_status_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invite_friends/invite_friends_page.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invite_friends/invite_friends_view_model.dart';
import 'package:flutter/material.dart';

// Screens of the friends flow that are opened from more than one place.
// Each screen gets a new ViewModel and disposes it when it closes.

Future<void> openFriendRequests(BuildContext context, {bool replace = false}) {
  final route = MaterialPageRoute<void>(
    builder: (context) =>
        FriendRequestsPage(viewModel: getIt<FriendRequestsViewModel>()),
  );
  return replace
      ? Navigator.pushReplacement(context, route)
      : Navigator.push(context, route);
}

// After sending a request the status replaces the screen that sent it,
// so going back does not show the form again
Future<void> openInvitationStatus(
  BuildContext context,
  int friendshipId, {
  bool replace = false,
}) {
  final route = MaterialPageRoute<void>(
    builder: (context) => InvitationStatusPage(
      viewModel: getIt<InvitationStatusViewModel>(),
      friendshipId: friendshipId,
    ),
  );
  return replace
      ? Navigator.pushReplacement(context, route)
      : Navigator.push(context, route);
}

Future<void> openInviteFriends(BuildContext context) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          InviteFriendsPage(viewModel: getIt<InviteFriendsViewModel>()),
    ),
  );
}

Future<void> openChooseContacts(BuildContext context) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          ChooseContactsPage(viewModel: getIt<ChooseContactsViewModel>()),
    ),
  );
}

// Also opened by the Share button of the profile
Future<void> openInvitationCode(BuildContext context) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          InvitationCodePage(viewModel: getIt<InvitationCodeViewModel>()),
    ),
  );
}
