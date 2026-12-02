import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/core/widgets/empty_state_message.dart';
import 'package:ecomind_parents/core/widgets/person_row.dart';
import 'package:ecomind_parents/core/widgets/tab_error.dart';
import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/users/domain/friend.dart';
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
        return _FriendsList(friends: overview.friends);
      },
    );
  }
}

class _FriendsList extends StatelessWidget {
  const new({required this.friends});
  final List<Friend> friends;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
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
        const SizedBox(height: 4),
        if (friends.isEmpty)
          EmptyStateMessage(
            title: l10n.friendsEmptyTitle,
            message: l10n.friendsEmptyMessage,
          )
        else
          for (final friend in friends)
            PersonRow(
              name: friend.name,
              subtitle: friend.socialRole == SocialRole.parent
                  ? l10n.roleParent
                  : l10n.roleStudent,
              avatarImageReference: friend.avatarImageReference,
            ),
      ],
    );
  }
}
