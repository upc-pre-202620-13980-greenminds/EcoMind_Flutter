import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/core/widgets/empty_state_message.dart';
import 'package:ecomind_parents/core/widgets/person_row.dart';
import 'package:ecomind_parents/core/widgets/tab_error.dart';
import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/features/users/domain/friend.dart';
import 'package:ecomind_parents/features/users/presentation/friends/find_friends/find_friends_page.dart';
import 'package:ecomind_parents/features/users/presentation/friends/find_friends/find_friends_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_messages.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_profile/friend_profile_page.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_profile/friend_profile_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_requests/friend_requests_page.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_requests/friend_requests_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friends_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Friends tab of the profile: the accepted friends, as in the student app.
// The tab is built again each time it is selected, so the list is always fresh.
class FriendsTabContent extends StatefulWidget {
  const new({super.key});

  @override
  State<FriendsTabContent> createState() => _FriendsTabContentState();
}

class _FriendsTabContentState extends State<FriendsTabContent> {
  final FriendsViewModel viewModel = getIt<FriendsViewModel>();

  @override
  void initState() {
    super.initState();
    viewModel.loadFriends();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  // Also used from the search, to answer the request of a user
  static Future<void> openRequests(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            FriendRequestsPage(viewModel: getIt<FriendRequestsViewModel>()),
      ),
    );
  }

  Future<void> openFindFriends() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FindFriendsPage(
          viewModel: getIt<FindFriendsViewModel>(),
          onOpenRequests: openRequests,
        ),
      ),
    );
    // A request sent or answered there changes the list or the counter
    if (mounted) {
      viewModel.loadFriends();
    }
  }

  Future<void> openFriendProfile(int friendId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FriendProfilePage(
          viewModel: getIt<FriendProfileViewModel>(),
          friendId: friendId,
        ),
      ),
    );
    // The friend may have been removed there
    if (mounted) {
      viewModel.loadFriends();
    }
  }

  Future<void> openFriendRequests() async {
    await openRequests(context);
    if (mounted) {
      viewModel.loadFriends();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final state = viewModel.state;
        final overview = state.overview;

        if (overview == null) {
          if (state.errorMessage != null) {
            return TabError(onRetry: viewModel.loadFriends);
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: CircularProgressIndicator(semanticsLabel: l10n.loading),
          );
        }
        return _FriendsContent(
          overview: overview,
          onFindFriends: openFindFriends,
          onOpenRequests: openFriendRequests,
          onOpenFriend: openFriendProfile,
        );
      },
    );
  }
}

class _FriendsContent extends StatelessWidget {
  const new({
    required this.overview,
    required this.onFindFriends,
    required this.onOpenRequests,
    required this.onOpenFriend,
  });
  final FriendsOverview overview;
  final VoidCallback onFindFriends;
  final VoidCallback onOpenRequests;
  final ValueChanged<int> onOpenFriend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final friends = overview.friends;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.friendsCount(friends.length),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
            TextLink(text: l10n.findFriendsTitle, onPressed: onFindFriends),
          ],
        ),
        const SizedBox(height: 4),
        _FriendRequestsRow(
          pendingRequests: overview.pendingRequests,
          onPressed: onOpenRequests,
        ),
        const SizedBox(height: 8),
        if (friends.isEmpty)
          EmptyStateMessage(
            title: l10n.friendsEmptyTitle,
            message: l10n.friendsEmptyMessage,
          )
        else
          for (final friend in friends)
            PersonRow(
              name: friend.name,
              subtitle: friend.socialRole.text(l10n),
              avatarImageReference: friend.avatarImageReference,
              onTap: () => onOpenFriend(friend.userId),
            ),
      ],
    );
  }
}

// Card that opens the friend requests and shows how many wait for an answer
class _FriendRequestsRow extends StatelessWidget {
  const new({required this.pendingRequests, required this.onPressed});
  final int pendingRequests;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: colorScheme.outlineVariant),
    );

    return Semantics(
      button: true,
      label: l10n.friendRequestsRowDescription(pendingRequests),
      excludeSemantics: true,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.friendRequestsTitle,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    '$pendingRequests',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
