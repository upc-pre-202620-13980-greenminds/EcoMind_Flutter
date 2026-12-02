import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/core/widgets/screen_header.dart';
import 'package:ecomind_parents/features/quests/domain/collaborative_quest.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_feature_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_page.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_tile.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class QuestInvitationsPage extends StatefulWidget {
  const QuestInvitationsPage({super.key, required this.repository});
  final QuestFeatureViewModel repository;
  @override
  State<QuestInvitationsPage> createState() => _QuestInvitationsPageState();
}

class _QuestInvitationsPageState extends State<QuestInvitationsPage> {
  late Future<List<QuestInvitation>> _invitations = widget
      .repository
      .collaborative
      .invitations();
  int? _opening;
  bool _error = false;
  Future<void> _refresh() async {
    setState(
      () => _invitations = widget.repository.collaborative.invitations(),
    );
    try {
      await _invitations;
    } catch (_) {
      /* Rendered by FutureBuilder. */
    }
  }

  Future<void> _open(QuestInvitation invitation) async {
    if (_opening != null) return;
    setState(() {
      _opening = invitation.memberId;
      _error = false;
    });
    try {
      final quest = await widget.repository.getQuest(invitation.questId);
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              QuestDetailsPage(viewModel: widget.repository.details(quest)),
        ),
      );
      if (mounted) await _refresh();
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _opening = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: l.partyInvitations),
            if (_error)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l.partyError,
                  style: TextStyle(color: colors.error),
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: FutureBuilder<List<QuestInvitation>>(
                  future: _invitations,
                  builder: (context, snapshot) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !snapshot.hasData)
                        const Center(child: CircularProgressIndicator())
                      else if (snapshot.hasError && !snapshot.hasData) ...[
                        Text(l.partyError),
                      ] else if (snapshot.data!.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 40,
                            horizontal: 12,
                          ),
                          child: Column(
                            spacing: 20,
                            children: [
                              Icon(
                                Icons.mark_email_read_outlined,
                                size: 44,
                                color: colors.primary,
                              ),
                              Text(
                                l.partyEmptyInvitations,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        for (final invitation in snapshot.data!)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: colors.outlineVariant,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 18,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 14,
                                      children: [
                                        const QuestTile(
                                          theme: 'COLLABORATIVE',
                                          size: 64,
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            spacing: 8,
                                            children: [
                                              Text(
                                                invitation.title,
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              Text(
                                                l.partyUser(
                                                  invitation.organizerId,
                                                ),
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: colors
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    PillButton(
                                      text: l.familyPlanViewQuest,
                                      faceColor: const Color(0xff33aaff),
                                      shadowColor: const Color(0xff5465f5),
                                      enabled:
                                          _opening == null ||
                                          _opening == invitation.memberId,
                                      isLoading:
                                          _opening == invitation.memberId,
                                      onPressed: () => _open(invitation),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
