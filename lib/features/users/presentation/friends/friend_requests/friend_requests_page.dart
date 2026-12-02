import 'package:ecomind_parents/core/widgets/person_row.dart';
import 'package:ecomind_parents/core/widgets/tab_error.dart';
import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/features/main/secondary_scaffold.dart';
import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_messages.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_requests/friend_requests_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_routes.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Frames 33 to 35 of the student app: requests received and sent
class FriendRequestsPage extends StatefulWidget {
  final FriendRequestsViewModel viewModel;
  const new({super.key, required this.viewModel});

  @override
  State<FriendRequestsPage> createState() => _FriendRequestsPageState();
}

class _FriendRequestsPageState extends State<FriendRequestsPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadRequests();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> openStatus(int friendshipId) async {
    await openInvitationStatus(context, friendshipId);
    // The friend may have answered meanwhile
    if (mounted) {
      widget.viewModel.loadRequests();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = widget.viewModel;

    return SecondaryScaffold(
      title: l10n.friendRequestsTitle,
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final state = viewModel.state;
          final requests = state.requests;

          if (requests == null) {
            if (state.errorMessage != null) {
              return TabError(onRetry: viewModel.loadRequests);
            }
            return Center(
              child: CircularProgressIndicator(semanticsLabel: l10n.loading),
            );
          }
          // Both sections are always shown, as in frame 34, even when one is empty
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _SectionTitle(
                text: l10n.friendRequestsReceived(requests.received.length),
              ),
              if (requests.received.isEmpty)
                _EmptySectionText(text: l10n.friendRequestsReceivedEmpty)
              else
                for (final request in requests.received)
                  _ReceivedRequestRow(
                    request: request,
                    isAnswering: state.answeringId == request.friendshipId,
                    errorText: state.errorFriendshipId == request.friendshipId
                        ? state.rowError?.friendText(l10n)
                        : null,
                    onAccept: () => viewModel.accept(request.friendshipId),
                    onDecline: () => viewModel.decline(request.friendshipId),
                  ),
              const SizedBox(height: 40),
              _SectionTitle(
                text: l10n.friendRequestsSent(requests.sent.length),
              ),
              if (requests.sent.isEmpty)
                _EmptySectionText(text: l10n.friendRequestsSentEmpty)
              else
                for (final request in requests.sent)
                  _SentRequestRow(
                    request: request,
                    onOpen: () => openStatus(request.friendshipId),
                  ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const new({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _EmptySectionText extends StatelessWidget {
  const new({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: _NoticeText(text: text),
    );
  }
}

class _NoticeText extends StatelessWidget {
  const new({required this.text, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _ReceivedRequestRow extends StatelessWidget {
  const new({
    required this.request,
    required this.isAnswering,
    required this.errorText,
    required this.onAccept,
    required this.onDecline,
  });
  final FriendRequest request;
  final bool isAnswering;
  final String? errorText;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PersonRow(name: request.name, subtitle: request.socialRole.text(l10n)),
        // Accept and Decline go under the divider, aligned to the right
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 8,
          children: [
            if (isAnswering)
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
            else ...[
              TextLink(
                text: l10n.friendRequestsAccept,
                fontSize: 14,
                semanticLabel: l10n.friendRequestsAcceptDescription(
                  request.name,
                ),
                onPressed: onAccept,
              ),
              TextLink(
                text: l10n.friendRequestsDecline,
                fontSize: 14,
                semanticLabel: l10n.friendRequestsDeclineDescription(
                  request.name,
                ),
                onPressed: onDecline,
              ),
            ],
          ],
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _NoticeText(
                text: error,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}

// Frame 34 shows a pending request and frame 35 a declined one
class _SentRequestRow extends StatelessWidget {
  const new({required this.request, required this.onOpen});
  final FriendRequest request;
  // Opens the invitation status
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDeclined = request.status == FriendshipStatus.rejected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PersonRow(
          name: request.name,
          subtitle: isDeclined
              ? l10n.friendRequestsStatusDeclined
              : l10n.friendRequestsStatusPending,
          onTap: onOpen,
          trailing: isDeclined
              ? null
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    l10n.findFriendsSent,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
        ),
        if (isDeclined)
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                _NoticeText(text: l10n.friendRequestsDeclinedNotice),
                _NoticeText(text: l10n.friendRequestsRetryNotice),
              ],
            ),
          ),
      ],
    );
  }
}
