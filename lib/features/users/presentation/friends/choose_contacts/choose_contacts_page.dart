import 'package:ecomind_parents/core/widgets/empty_state_message.dart';
import 'package:ecomind_parents/core/widgets/labeled_text_field.dart';
import 'package:ecomind_parents/core/widgets/person_row.dart';
import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/core/widgets/tab_error.dart';
import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/features/main/secondary_scaffold.dart';
import 'package:ecomind_parents/features/users/domain/user_search_result.dart';
import 'package:ecomind_parents/features/users/presentation/friends/choose_contacts/choose_contacts_state.dart';
import 'package:ecomind_parents/features/users/presentation/friends/choose_contacts/choose_contacts_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_messages.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_routes.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Choose contacts of the student app: the contacts are EcoMind users that
// are not friends yet, as in the Kotlin application
class ChooseContactsPage extends StatefulWidget {
  final ChooseContactsViewModel viewModel;
  const new({super.key, required this.viewModel});

  @override
  State<ChooseContactsPage> createState() => _ChooseContactsPageState();
}

class _ChooseContactsPageState extends State<ChooseContactsPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(onStateChanged);
    widget.viewModel.search();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(onStateChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  // With one invitation its status is shown; with several, the sent requests
  void onStateChanged() {
    final sent = widget.viewModel.state.sent;
    if (sent == null || !mounted) {
      return;
    }
    widget.viewModel.removeListener(onStateChanged);
    if (sent.length == 1) {
      openInvitationStatus(context, sent.first.id, replace: true);
    } else {
      openFriendRequests(context, replace: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final viewModel = widget.viewModel;

    return SecondaryScaffold(
      title: l10n.chooseContactsTitle,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, child) {
            final state = viewModel.state;
            final sendError = state.sendError;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabeledTextField(
                  label: l10n.chooseContactsSearchLabel,
                  hintText: l10n.chooseContactsSearchHint,
                  bordered: true,
                  onChanged: viewModel.onQueryChange,
                  textInputAction: TextInputAction.search,
                  textCapitalization: TextCapitalization.words,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 8),
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.chooseContactsSelected(state.selected.length),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                Expanded(child: _contactList(state, l10n)),
                if (sendError != null)
                  Semantics(
                    liveRegion: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        sendError.friendText(l10n),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                PillButton(
                  text: l10n.chooseContactsSend,
                  isLoading: state.isSending,
                  enabled: state.selected.isNotEmpty,
                  onPressed: viewModel.sendSelected,
                ),
                Center(
                  child: TextLink(
                    text: l10n.cancel,
                    fontSize: 14,
                    onPressed: state.isSending
                        ? null
                        : () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _contactList(ChooseContactsState state, AppLocalizations l10n) {
    final viewModel = widget.viewModel;
    final selected = state.selected;
    final contacts = state.contacts;

    if (state.isLoading && contacts.isEmpty && selected.isEmpty) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      );
    }
    if (state.errorMessage != null) {
      return TabError(onRetry: viewModel.search);
    }
    if (contacts.isEmpty && selected.isEmpty) {
      return EmptyStateMessage(
        title: l10n.findFriendsEmptyTitle,
        message: l10n.findFriendsEmptyMessage,
      );
    }
    // The selected users go first, so it is easy to remove them
    return ListView.builder(
      itemCount: selected.length + contacts.length,
      itemBuilder: (context, index) {
        final isSelected = index < selected.length;
        final user = isSelected
            ? selected[index]
            : contacts[index - selected.length];
        return _ContactRow(
          user: user,
          isSelected: isSelected,
          enabled: !state.isSending,
          onToggle: () => viewModel.toggle(user),
        );
      },
    );
  }
}

class _ContactRow extends StatelessWidget {
  const new({
    required this.user,
    required this.isSelected,
    required this.enabled,
    required this.onToggle,
  });
  final UserSearchResult user;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PersonRow(
      name: user.name,
      subtitle: isSelected
          ? l10n.chooseContactsSelectedContact
          : l10n.chooseContactsContact,
      trailing: TextLink(
        text: isSelected
            ? l10n.chooseContactsSelectedAction
            : l10n.chooseContactsSelect,
        semanticLabel: isSelected
            ? l10n.chooseContactsUnselectDescription(user.name)
            : l10n.chooseContactsSelectDescription(user.name),
        onPressed: enabled ? onToggle : null,
      ),
    );
  }
}
