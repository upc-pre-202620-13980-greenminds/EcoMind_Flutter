import 'package:ecomind_parents/core/widgets/empty_state_message.dart';
import 'package:ecomind_parents/core/widgets/labeled_text_field.dart';
import 'package:ecomind_parents/core/widgets/person_row.dart';
import 'package:ecomind_parents/core/widgets/tab_error.dart';
import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/features/main/secondary_scaffold.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/user_search_result.dart';
import 'package:ecomind_parents/features/users/presentation/friends/find_friends/find_friends_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_messages.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Frames 11 and 12 of the student app; frame 36 when nobody matches
class FindFriendsPage extends StatefulWidget {
  final FindFriendsViewModel viewModel;
  // Opens the friend requests to answer the request of a user
  final Future<void> Function(BuildContext context) onOpenRequests;
  const new({super.key, required this.viewModel, required this.onOpenRequests});

  @override
  State<FindFriendsPage> createState() => _FindFriendsPageState();
}

class _FindFriendsPageState extends State<FindFriendsPage> {
  @override
  void initState() {
    super.initState();
    // An empty query lists every user, as the design shows before typing
    widget.viewModel.search();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> openRequests() async {
    await widget.onOpenRequests(context);
    // The answer may have changed the relation with the user
    widget.viewModel.search();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = widget.viewModel;

    return SecondaryScaffold(
      title: l10n.findFriendsTitle,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            LabeledTextField(
              label: l10n.findFriendsSearchLabel,
              hintText: l10n.findFriendsSearchHint,
              bordered: true,
              onChanged: viewModel.onQueryChange,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListenableBuilder(
                listenable: viewModel,
                builder: (context, child) {
                  final state = viewModel.state;

                  if (state.isLoading && state.results.isEmpty) {
                    return Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: l10n.loading,
                      ),
                    );
                  }
                  if (state.errorMessage != null) {
                    return TabError(onRetry: viewModel.search);
                  }
                  if (state.results.isEmpty) {
                    return EmptyStateMessage(
                      title: l10n.findFriendsEmptyTitle,
                      message: l10n.findFriendsEmptyMessage,
                    );
                  }
                  return ListView.builder(
                    itemCount: state.results.length,
                    itemBuilder: (context, index) {
                      final result = state.results[index];
                      final rowError = state.errorUserId == result.userId
                          ? state.rowError
                          : null;
                      return _UserRow(
                        result: result,
                        isSending: state.sendingToUserId == result.userId,
                        errorText: rowError?.friendText(l10n),
                        onAdd: () => viewModel.sendRequest(result.userId),
                        onReply: openRequests,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  const new({
    required this.result,
    required this.isSending,
    required this.errorText,
    required this.onAdd,
    required this.onReply,
  });
  final UserSearchResult result;
  final bool isSending;
  final String? errorText;
  final VoidCallback onAdd;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final error = errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PersonRow(
          name: result.name,
          subtitle: result.socialRole.text(l10n),
          trailing: _action(context, l10n),
        ),
        if (error != null)
          // The screen reader announces why the request was not sent
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                error,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: colorScheme.error,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // "Friends" and "Sent" are only labels; "Reply" and "Add" are actions
  Widget _action(BuildContext context, AppLocalizations l10n) {
    if (isSending) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            semanticsLabel: l10n.loading,
          ),
        ),
      );
    }
    return switch (result.relation) {
      FriendRelation.friends => _RelationLabel(text: l10n.findFriendsFriends),
      FriendRelation.requestSent => _RelationLabel(text: l10n.findFriendsSent),
      FriendRelation.requestReceived => TextLink(
        text: l10n.findFriendsReply,
        semanticLabel: l10n.findFriendsReplyDescription(result.name),
        onPressed: onReply,
      ),
      FriendRelation.none => TextLink(
        text: l10n.findFriendsAdd,
        semanticLabel: l10n.findFriendsAddDescription(result.name),
        onPressed: onAdd,
      ),
    };
  }
}

class _RelationLabel extends StatelessWidget {
  const new({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
