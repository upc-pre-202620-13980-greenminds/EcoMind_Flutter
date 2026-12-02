import 'package:ecomind_parents/core/widgets/person_row.dart';
import 'package:ecomind_parents/core/widgets/tab_error.dart';
import 'package:ecomind_parents/features/main/secondary_scaffold.dart';
import 'package:ecomind_parents/features/users/domain/friend_request.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invitation_status/invitation_status_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Frames 40 to 42 of the student app: state of a request the user sent
class InvitationStatusPage extends StatefulWidget {
  final InvitationStatusViewModel viewModel;
  final int friendshipId;
  const new({super.key, required this.viewModel, required this.friendshipId});

  @override
  State<InvitationStatusPage> createState() => _InvitationStatusPageState();
}

class _InvitationStatusPageState extends State<InvitationStatusPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadStatus(widget.friendshipId);
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = widget.viewModel;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final state = viewModel.state;
        final invitation = state.invitation;
        // Frame 40 calls the screen "Invitation sent"; frames 41 and 42, "Invitation status"
        final title = invitation?.status == InvitationStatus.awaiting
            ? l10n.invitationStatusSentTitle
            : l10n.invitationStatusTitle;

        return SecondaryScaffold(
          title: title,
          body: invitation == null
              ? state.errorMessage != null
                    ? TabError(
                        onRetry: () =>
                            viewModel.loadStatus(widget.friendshipId),
                      )
                    : Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: l10n.loading,
                        ),
                      )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _FriendRow(invitation: invitation),
                      const Divider(height: 24),
                      ..._details(invitation.status, l10n),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
        );
      },
    );
  }

  List<Widget> _details(InvitationStatus status, AppLocalizations l10n) {
    return switch (status) {
      // Frame 40
      InvitationStatus.awaiting => [
        const SizedBox(height: 14),
        _StatusBox(text: l10n.invitationStatusSentBox, fontSize: 14),
        const SizedBox(height: 19),
        _NoticeText(text: l10n.invitationStatusWaiting),
        const SizedBox(height: 6),
        _NoticeText(text: l10n.invitationStatusExpires),
      ],
      // Frame 41
      InvitationStatus.noResponse => [
        const SizedBox(height: 20),
        _CenteredMessage(
          title: l10n.invitationStatusNoResponseTitle,
          message: l10n.invitationStatusNoResponseMessage,
        ),
      ],
      // Frame 42 also shows an invitation bonus, left out because it belongs
      // to another bounded context
      InvitationStatus.joined => [
        const SizedBox(height: 26),
        _StatusBox(text: l10n.invitationStatusJoined, fontSize: 17),
      ],
      // Same texts as a declined request in the friend requests
      InvitationStatus.declined => [
        const SizedBox(height: 4),
        _NoticeText(text: l10n.friendRequestsDeclinedNotice),
        const SizedBox(height: 4),
        _NoticeText(text: l10n.friendRequestsRetryNotice),
      ],
    };
  }
}

class _FriendRow extends StatelessWidget {
  const new({required this.invitation});
  final InvitationDetails invitation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subtitle = switch (invitation.status) {
      InvitationStatus.awaiting => l10n.invitationStatusAwaiting,
      InvitationStatus.noResponse => l10n.invitationStatusNoResponseSubtitle,
      InvitationStatus.joined => l10n.invitationStatusJoinedSubtitle,
      InvitationStatus.declined => l10n.friendRequestsStatusDeclined,
    };

    return PersonRow(
      name: invitation.name,
      subtitle: subtitle,
      trailing: invitation.status == InvitationStatus.joined
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.invitationStatusFriend,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            )
          : null,
    );
  }
}

// Light green box of frames 40 and 42
class _StatusBox extends StatelessWidget {
  const new({required this.text, required this.fontSize});
  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 48),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: fontSize,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const new({required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: Column(
        spacing: 16,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: colorScheme.primary,
              ),
            ),
          ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeText extends StatelessWidget {
  const new({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
