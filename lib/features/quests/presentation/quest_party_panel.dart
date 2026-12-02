import 'dart:async';

import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/core/widgets/user_avatar.dart';
import 'package:ecomind_parents/features/quests/domain/collaborative_quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_failure.dart';
import 'package:ecomind_parents/features/quests/infrastructure/collaborative_quest_repository.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class QuestPartyPanel extends StatefulWidget {
  const QuestPartyPanel({
    super.key,
    required this.questId,
    required this.repository,
    required this.details,
    required this.onReload,
    required this.onStart,
    required this.showActions,
    required this.enabled,
    this.onBusyChanged,
    this.refreshVersion = 0,
    this.loadingDetails = false,
    this.layoutBuilder,
    this.suppressError = false,
  });
  final int questId;
  final CollaborativeQuestRepository repository;
  final QuestDetails? details;
  final Future<void> Function() onReload;
  final Future<void> Function() onStart;
  final bool showActions;
  final bool enabled;
  final ValueChanged<bool>? onBusyChanged;
  final int refreshVersion;
  final bool loadingDetails;
  final bool suppressError;
  final Widget Function(Widget content, Widget actions)? layoutBuilder;
  @override
  State<QuestPartyPanel> createState() => _QuestPartyPanelState();
}

class _QuestPartyPanelState extends State<QuestPartyPanel> {
  final _revision = ValueNotifier(0);
  QuestParty? _party;
  List<QuestInvitation> _invitations = [];
  final Map<int, QuestPerson> _people = {};
  List<QuestPerson>? _friends;
  bool _busy = true;
  bool _error = false;
  Object? _failureCause;
  bool _creationUncertain = false;
  int _loadVersion = 0;
  String _query = '';
  bool get _active => widget.details?.assignment?.isPending == true;
  bool get _ready =>
      !_busy && !_error && widget.enabled && widget.details != null;
  bool get _canCreate =>
      !_active &&
      _party?.isEnrolled != true &&
      widget.details?.activities.isNotEmpty == true;
  bool get _canInvite => _party?.isOwner == true && _party!.allows('canInvite');
  bool get _supported =>
      widget.details?.activities.isNotEmpty == true &&
      widget.details!.activities.every((a) => a.type == 'CHECKBOX');

  @override
  void initState() {
    super.initState();
    _run(_load);
  }

  @override
  void dispose() {
    _revision.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(QuestPartyPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshVersion != oldWidget.refreshVersion && !_busy) {
      _run(_load);
    }
  }

  void _update(VoidCallback action) {
    if (!mounted) return;
    setState(action);
    _revision.value++;
  }

  Future<void> _load() async {
    final version = ++_loadVersion;
    final (party, invitations) = await (
      widget.repository.state(widget.questId),
      widget.repository.invitations(),
    ).wait;
    if (!mounted || version != _loadVersion) return;
    final received = invitations
        .where((i) => i.questId == widget.questId)
        .toList();
    _update(() {
      _party = party;
      _invitations = received;
    });
    // Names and avatars enhance the screen; they do not block its actions.
    unawaited(
      widget.repository
          .people({
            ...party.members.where((m) => m.isVisible).map((m) => m.userId),
            ...received.map((i) => i.organizerId),
          })
          .then((people) {
            if (mounted && version == _loadVersion) {
              _update(() => _people.addAll(people));
            }
          }),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    _update(() {
      _busy = true;
      _error = false;
      _failureCause = null;
    });
    await Future<void>.value();
    if (!mounted) return;
    widget.onBusyChanged?.call(true);
    try {
      await action();
    } catch (error) {
      reportQuestFailure(
        'collaborative state or action for quest ${widget.questId}',
        error,
      );
      _update(() {
        _error = true;
        _failureCause = error;
      });
    } finally {
      if (mounted) {
        _update(() => _busy = false);
        widget.onBusyChanged?.call(false);
      }
    }
  }

  Future<void> _refresh() async {
    await (widget.onReload(), _load()).wait;
    // The parent supplies the updated assignment in the next frame.
    if (mounted) await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _change(
    Future<void> Function() action, {
    bool reloadDetails = true,
  }) => _run(() async {
    await action();
    if (reloadDetails) {
      await _refresh();
    } else {
      await _load();
    }
  });

  Future<bool> _confirm(String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) {
          final l = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(l.partyConfirmTitle),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.partyDismiss),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.partyConfirm),
              ),
            ],
          );
        },
      ) ??
      false;

  Future<void> _destructive(
    String message,
    Future<void> Function() action, {
    bool reloadDetails = true,
  }) async {
    if (await _confirm(message) && mounted && _ready) {
      await _change(action, reloadDetails: reloadDetails);
    }
  }

  Future<void> _openFriends() async {
    if (_canCreate &&
        _invitations.isNotEmpty &&
        !await _confirm(AppLocalizations.of(context).partyReceivedWarning)) {
      return;
    }
    if (!mounted || !_ready) return;
    _query = '';
    final page = _openPage(friends: true);
    await _run(() async {
      final friends = widget.repository.friends();
      // Start loading friends immediately, alongside session preparation.
      final preparation = () async {
        if (_creationUncertain) await _load();
        if (_party?.isEnrolled != true) {
          _creationUncertain = true;
          await widget.repository.create(widget.questId);
          _creationUncertain = false;
          await _load();
        }
      }();
      final (loaded, _) = await (friends, preparation).wait;
      _update(() => _friends = loaded);
    });
    await page;
  }

  Future<void> _start() async {
    final l = AppLocalizations.of(context);
    if (!_active) {
      final pending =
          _party?.isOwner == true &&
          _party!.members.any((m) => m.status == 'PENDING');
      final received = _party?.isEnrolled != true && _invitations.isNotEmpty;
      if ((pending || received) &&
          !await _confirm(
            pending ? l.partyStartWarning : l.partyReceivedWarning,
          )) {
        return;
      }
    }
    if (!mounted || !_ready) return;
    await _run(() async {
      await _refresh();
      if (!_active && _party?.isOwner == true) {
        if (!_party!.allows('canStart')) return;
        await widget.repository.start(_party!.sessionId!);
        await _refresh();
      } else if (!_active && _party?.isEnrolled == true) {
        return;
      }
      await widget.onStart();
    });
  }

  String _name(int id) =>
      _people[id]?.name ?? AppLocalizations.of(context).partyUser(id);

  Widget _blueButton(
    String text,
    VoidCallback action, {
    required bool enabled,
  }) => PillButton(
    text: text,
    onPressed: action,
    enabled: enabled,
    buttonHeight: 52,
    faceColor: const Color(0xff3dadff),
    shadowColor: const Color(0xff496be7),
  );

  Widget _loading() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Center(
      child: SizedBox.square(
        dimension: 26,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          semanticsLabel: AppLocalizations.of(context).loading,
        ),
      ),
    ),
  );

  Widget _failure() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Text(
      questFailureText(
        _failureCause!,
        AppLocalizations.of(context),
        collaborative: true,
      ),
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = _party;
    final enrolled = p?.isEnrolled == true;
    final content = Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if ((_busy && _party == null) ||
              (widget.loadingDetails &&
                  widget.details == null &&
                  widget.showActions))
            _loading(),
          if (_error && !widget.suppressError) _failure(),
          if (_invitations.isNotEmpty) ...[
            Text(
              l.partyInvitations,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final invitation in _invitations)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: UserAvatar(
                    name: _name(invitation.organizerId),
                    imageReference: _people[invitation.organizerId]?.avatar,
                  ),
                  title: Text(_name(invitation.organizerId)),
                  subtitle: Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: _ready && !enrolled && !_active
                            ? () => _change(
                                () => widget.repository.accept(
                                  invitation.memberId,
                                ),
                              )
                            : null,
                        child: Text(l.partyAccept),
                      ),
                      TextButton(
                        onPressed: _ready
                            ? () => _change(
                                () => widget.repository.decline(
                                  invitation.memberId,
                                ),
                                reloadDetails: false,
                              )
                            : null,
                        child: Text(l.partyDecline),
                      ),
                    ],
                  ),
                ),
              ),
            if (enrolled || _active) Text(l.partyAcceptBlocked),
            const SizedBox(height: 16),
          ],
          if (enrolled) ...[
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                title: Text(l.partyParticipants),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final member in p!.members.where((m) => m.isVisible))
                        Opacity(
                          opacity: member.status == 'PENDING' ? .45 : 1,
                          child: Tooltip(
                            message: _name(member.userId),
                            child: UserAvatar(
                              name: _name(member.userId),
                              imageReference: _people[member.userId]?.avatar,
                              size: 34,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _busy ? null : () => _openPage(friends: false),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
    final actions = Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showActions) ...[
            _blueButton(
              _active ? l.questsContinue : l.partyStart,
              _start,
              enabled:
                  _ready &&
                  _supported &&
                  (_active ||
                      (enrolled
                          ? p!.isOwner && p.allows('canStart')
                          : _canCreate)),
            ),
            const SizedBox(height: 12),
            if (_canInvite || _canCreate)
              _blueButton(l.partyInviteFriends, _openFriends, enabled: _ready),
            if (enrolled && !p!.isOwner && !_active)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(l.partyWaiting),
              ),
            if (!_supported && widget.details != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(l.questsActivitiesUnavailable),
              ),
          ],
          if (enrolled && p!.allows('canLeave')) ...[
            const SizedBox(height: 12),
            _blueButton(
              l.partyLeave,
              () => _destructive(
                l.partyLeaveWarning,
                () => widget.repository.leave(p.currentMember!.id),
              ),
              enabled: _ready,
            ),
          ],
        ],
      ),
    );
    return widget.layoutBuilder?.call(content, actions) ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [content, actions],
        );
  }

  Future<void> _openPage({required bool friends}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (pageContext) => ListenableBuilder(
          listenable: _revision,
          builder: (context, _) {
            final l = AppLocalizations.of(context);
            return PopScope(
              canPop: !_busy,
              child: Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: const Icon(Icons.chevron_left),
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: _busy ? null : () => Navigator.pop(pageContext),
                  ),
                  title: Text(
                    friends ? l.partyInviteFriends : l.partyParticipants,
                  ),
                ),
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (friends) ...[
                          TextField(
                            style: const TextStyle(fontSize: 16),
                            onChanged: (value) => _update(
                              () => _query = value.trim().toLowerCase(),
                            ),
                            decoration: InputDecoration(
                              labelText: l.partySearch,
                              labelStyle: const TextStyle(fontSize: 16),
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () => _busy
                                ? Future<void>.value()
                                : _run(() async {
                                    if (friends) {
                                      final (loaded, _) = await (
                                        widget.repository.friends(),
                                        _load(),
                                      ).wait;
                                      _update(() => _friends = loaded);
                                    } else {
                                      await _refresh();
                                    }
                                  }),
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                if (_error) _failure(),
                                if (_busy &&
                                    (friends
                                        ? _friends == null
                                        : _party == null))
                                  _loading(),
                                if (friends)
                                  ..._friendRows()
                                else
                                  ..._memberRows(),
                              ],
                            ),
                          ),
                        ),
                        if (!friends && _party?.isOwner == true) ...[
                          const SizedBox(height: 20),
                          _blueButton(
                            l.partyInviteFriends,
                            _openFriends,
                            enabled: _ready && _canInvite,
                          ),
                          if (_party!.allows('canDeleteSession')) ...[
                            const SizedBox(height: 12),
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: Theme.of(context)
                                    .colorScheme
                                    .error,
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: _ready
                                  ? () async {
                                      await _destructive(
                                        l.partyCancelWarning,
                                        () => widget.repository.cancel(
                                          _party!.sessionId!,
                                        ),
                                      );
                                      if (pageContext.mounted &&
                                          !_error &&
                                          _party?.isEnrolled != true) {
                                        Navigator.pop(pageContext);
                                      }
                                    }
                                  : null,
                              child: Text(l.partyCancelSession),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _friendRows() {
    final l = AppLocalizations.of(context);
    final friends = _friends;
    if (friends == null) return [];
    final matches = friends
        .where(
          (p) =>
              (p.name ?? '').toLowerCase().contains(_query) ||
              '${p.id}' == _query,
        )
        .toList();
    return [
      if (friends.isEmpty) Text(l.partyNoFriends),
      if (friends.isNotEmpty && matches.isEmpty) Text(l.partyNoMatches),
      for (final friend in matches)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final member = _party?.members
                  .where((m) => m.userId == friend.id)
                  .firstOrNull;
              final unavailable =
                  _party?.unavailableUserIds.contains(friend.id) == true;
              final action = TextButton(
                style: TextButton.styleFrom(
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  minimumSize: const Size(80, 48),
                ),
                onPressed:
                    _ready && _canInvite && member == null && !unavailable
                    ? () => _change(
                        () => widget.repository.invite(
                          _party!.sessionId!,
                          friend.id,
                        ),
                        reloadDetails: false,
                      )
                    : null,
                child: Text(
                  member?.status == 'PENDING'
                      ? l.partyInvited
                      : member?.status == 'ACCEPTED'
                      ? l.partyJoined
                      : unavailable || member != null
                      ? l.partyUnavailable
                      : l.partyInvite,
                  textAlign: TextAlign.center,
                ),
              );
              final stacked =
                  constraints.maxWidth < 340 &&
                  MediaQuery.textScalerOf(context).scale(16) > 19;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      UserAvatar(
                        name: friend.name ?? l.partyUser(friend.id),
                        imageReference: friend.avatar,
                        size: 38,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          friend.name ?? l.partyUser(friend.id),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      if (!stacked) ...[
                        const SizedBox(width: 10),
                        Flexible(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: action,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (stacked)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: action,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
    ];
  }

  List<Widget> _memberRows() {
    final l = AppLocalizations.of(context);
    final p = _party;
    if (p == null || !p.isEnrolled) return [];
    return [
      for (final status in ['ACCEPTED', 'PENDING']) ...[
        if (p.members.any((m) => m.status == status)) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 12),
            child: Text(
              status == 'ACCEPTED' ? l.partyAccepted : l.partyPending,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final member in p.members.where((m) => m.status == status))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              leading: Opacity(
                opacity: status == 'PENDING' ? .45 : 1,
                child: UserAvatar(
                  name: _name(member.userId),
                  imageReference: _people[member.userId]?.avatar,
                  size: 38,
                ),
              ),
              title: Text(_name(member.userId)),
              subtitle: member.role == 'OWNER' ? Text(l.partyOwner) : null,
              trailing:
                  p.isOwner &&
                      member.role != 'OWNER' &&
                      p.allows('canRemoveMembers')
                  ? TextButton(
                      onPressed: _ready
                          ? () => _destructive(
                              l.partyRemoveWarning,
                              () => widget.repository.remove(member.id),
                              reloadDetails: false,
                            )
                          : null,
                      child: Text(l.partyRemove),
                    )
                  : null,
            ),
        ],
      ],
    ];
  }
}
