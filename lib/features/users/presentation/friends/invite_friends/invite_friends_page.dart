import 'package:ecomind_parents/core/widgets/labeled_text_field.dart';
import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/features/main/secondary_scaffold.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_messages.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_routes.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invite_friends/invite_friends_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Invite friends of the student app (frames 37 to 39): ways to invite a friend
// and the field to use the code of a friend
class InviteFriendsPage extends StatefulWidget {
  final InviteFriendsViewModel viewModel;
  const new({super.key, required this.viewModel});

  @override
  State<InviteFriendsPage> createState() => _InviteFriendsPageState();
}

class _InviteFriendsPageState extends State<InviteFriendsPage> {
  // The code is shown as "XXXX XXXX", so it has 8 characters and a space
  static const int _maxCodeLength = 9;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(onStateChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(onStateChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  // When the request with the code is created, its status replaces this screen
  void onStateChanged() {
    final friendshipId = widget.viewModel.state.sentFriendshipId;
    if (friendshipId != null && mounted) {
      widget.viewModel.removeListener(onStateChanged);
      openInvitationStatus(context, friendshipId, replace: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final viewModel = widget.viewModel;

    return SecondaryScaffold(
      title: l10n.inviteFriendsTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.inviteFriendsSubtitle,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            _MethodCard(
              title: l10n.inviteFriendsContacts,
              description: l10n.inviteFriendsContactsHint,
              onPressed: () => openChooseContacts(context),
            ),
            const SizedBox(height: 16),
            _MethodCard(
              title: l10n.inviteFriendsCode,
              description: l10n.inviteFriendsCodeHint,
              onPressed: () => openInvitationCode(context),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 32, bottom: 24),
              child: Divider(),
            ),
            Semantics(
              header: true,
              child: Text(
                l10n.inviteCodeRedeemTitle,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: viewModel,
              builder: (context, child) {
                final state = viewModel.state;
                return Column(
                  children: [
                    LabeledTextField(
                      label: l10n.inviteCodeRedeemLabel,
                      hintText: l10n.inviteCodeRedeemHint,
                      bordered: true,
                      enabled: !state.isSending,
                      errorText: state.codeError?.friendText(l10n),
                      onChanged: viewModel.onCodeChange,
                      onSubmitted: (_) => viewModel.redeemCode(),
                      textInputAction: TextInputAction.send,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(_maxCodeLength),
                      ],
                    ),
                    const SizedBox(height: 24),
                    PillButton(
                      text: l10n.inviteCodeRedeemSend,
                      isLoading: state.isSending,
                      onPressed: viewModel.redeemCode,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// Card with a way to invite, such as "Choose contacts"
class _MethodCard extends StatelessWidget {
  const new({
    required this.title,
    required this.description,
    required this.onPressed,
  });
  final String title;
  final String description;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: colorScheme.outlineVariant),
    );

    return Semantics(
      button: true,
      child: Material(
        color: colorScheme.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: 72,
              minWidth: double.infinity,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: colorScheme.primary,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: colorScheme.onSurfaceVariant,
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
