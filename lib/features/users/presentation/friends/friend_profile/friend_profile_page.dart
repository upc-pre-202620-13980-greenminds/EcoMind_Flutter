import 'package:ecomind_parents/core/widgets/tab_error.dart';
import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/core/widgets/user_avatar.dart';
import 'package:ecomind_parents/features/main/secondary_scaffold.dart';
import 'package:ecomind_parents/features/users/domain/friend_profile.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_messages.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_profile/friend_profile_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_stat.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Frames 13 and 14 of the student app: profile of a friend and the removal
class FriendProfilePage extends StatefulWidget {
  final FriendProfileViewModel viewModel;
  final int friendId;
  const new({super.key, required this.viewModel, required this.friendId});

  @override
  State<FriendProfilePage> createState() => _FriendProfilePageState();
}

class _FriendProfilePageState extends State<FriendProfilePage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(onStateChanged);
    widget.viewModel.loadProfile(widget.friendId);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(onStateChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  // Once the friendship is removed, the screen goes back to the Friends tab
  void onStateChanged() {
    if (widget.viewModel.state.isRemoved && mounted) {
      final name = widget.viewModel.state.profile?.name ?? '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).friendProfileRemoved(name),
          ),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = widget.viewModel;

    return SecondaryScaffold(
      title: l10n.friendProfileTitle,
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final state = viewModel.state;
          final profile = state.profile;

          if (profile == null) {
            if (state.errorMessage != null) {
              return TabError(
                onRetry: () => viewModel.loadProfile(widget.friendId),
              );
            }
            return Center(
              child: CircularProgressIndicator(semanticsLabel: l10n.loading),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _FriendHeader(profile: profile),
                // A user who is not a friend only sees the data, without the actions
                if (profile.friendshipId != null)
                  if (state.isConfirmingRemoval)
                    _RemoveFriendCard(
                      name: profile.name,
                      isRemoving: state.isRemoving,
                      error: state.removeError,
                      onConfirm: viewModel.confirmRemoval,
                      onCancel: viewModel.cancelRemoval,
                    )
                  else
                    _FriendshipActions(onRemove: viewModel.requestRemoval),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FriendHeader extends StatelessWidget {
  const new({required this.profile});
  final FriendProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        const SizedBox(height: 6),
        UserAvatar(
          name: profile.name,
          imageReference: profile.avatarImageReference,
          size: 76,
        ),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: Text(
            profile.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              fontSize: 22,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          profile.socialRole.text(l10n),
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 22),
        // Unlike the own profile, a friend does not see the gems
        Row(
          children: [
            Expanded(
              child: ProfileStat(
                value: profile.streak,
                label: l10n.profileStatStreak,
              ),
            ),
            Expanded(
              child: ProfileStat(
                value: profile.ecopoints,
                label: l10n.profileStatEcopoints,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Frame 13
class _FriendshipActions extends StatelessWidget {
  const new({required this.onRemove});
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 37),
      child: Column(
        spacing: 12,
        children: [
          Text(
            l10n.friendProfileYouAreFriends,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: colorScheme.primary,
            ),
          ),
          TextLink(
            text: l10n.friendProfileRemove,
            fontSize: 14,
            color: colorScheme.error,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

// Frame 14: the confirmation is a card inside the screen, not a dialog
class _RemoveFriendCard extends StatelessWidget {
  const new({
    required this.name,
    required this.isRemoving,
    required this.error,
    required this.onConfirm,
    required this.onCancel,
  });
  final String name;
  final bool isRemoving;
  final UsersError? error;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final removeError = error;

    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Card(
        margin: EdgeInsets.zero,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
          // The screen reader announces the question as soon as the card appears
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.friendProfileRemoveTitle(name),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  l10n.friendProfileRemoveMessage,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (removeError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorText(removeError, l10n),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 13),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (isRemoving)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            semanticsLabel: l10n.loading,
                          ),
                        ),
                      )
                    else
                      TextLink(
                        text: l10n.friendProfileRemove,
                        fontSize: 14,
                        color: colorScheme.error,
                        semanticLabel: l10n.friendProfileRemoveDescription(
                          name,
                        ),
                        onPressed: onConfirm,
                      ),
                    TextLink(
                      text: l10n.cancel,
                      fontSize: 14,
                      onPressed: isRemoving ? null : onCancel,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The 403 and 422 of the backend have their own text; the rest is a generic failure
  String _errorText(UsersError error, AppLocalizations l10n) {
    return switch (error) {
      UsersError.forbidden ||
      UsersError.friendshipInWaitingPeriod ||
      UsersError.connection => error.friendText(l10n),
      _ => l10n.friendProfileRemoveFailed,
    };
  }
}
