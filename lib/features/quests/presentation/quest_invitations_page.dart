import 'package:ecomind_parents/features/quests/domain/collaborative_quest.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_page.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class QuestInvitationsPage extends StatefulWidget {
  const QuestInvitationsPage({super.key, required this.repository});
  final QuestRepository repository;
  @override
  State<QuestInvitationsPage> createState() => _QuestInvitationsPageState();
}

class _QuestInvitationsPageState extends State<QuestInvitationsPage> {
  late Future<List<QuestInvitation>> _invitations = widget
      .repository
      .collaborative
      .invitations();
  bool _opening = false;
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
    if (_opening) return;
    setState(() {
      _opening = true;
      _error = false;
    });
    try {
      final quest = await widget.repository.getQuest(invitation.questId);
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              QuestDetailsPage(quest: quest, repository: widget.repository),
        ),
      );
      if (mounted) await _refresh();
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.partyInvitations)),
      body: Column(
        children: [
          if (_opening)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SizedBox.square(
                  dimension: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            ),
          if (_error) Text(l.partyError),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: FutureBuilder<List<QuestInvitation>>(
                future: _invitations,
                builder: (context, snapshot) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Center(child: CircularProgressIndicator())
                    else if (snapshot.hasError) ...[
                      Text(l.partyError),
                    ] else if (snapshot.data!.isEmpty)
                      Text(l.partyEmptyInvitations)
                    else
                      for (final invitation in snapshot.data!)
                        Card(
                          child: ListTile(
                            title: Text(invitation.title),
                            subtitle: Text(l.partyUser(invitation.organizerId)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _opening ? null : () => _open(invitation),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
