import 'dart:async';

import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/event_participation.dart';
import '../infrastructure/community_repository.dart';
import 'community_widgets.dart';
import 'event_chat_page.dart';

class CommunityEventCard extends StatefulWidget {
  const CommunityEventCard({
    super.key,
    required this.item,
    required this.repository,
    required this.onChanged,
  });

  final EventParticipation item;
  final CommunityRepository repository;
  final VoidCallback onChanged;

  @override
  State<CommunityEventCard> createState() => _CommunityEventCardState();
}

class _CommunityEventCardState extends State<CommunityEventCard> {
  Timer? _clock;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await operation();
      if (mounted) widget.onChanged();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(communityError(error))));
        widget.onChanged();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    final l10n = AppLocalizations.of(context);
    final item = widget.item;
    final family = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.event.name),
        content: Text(
          [
            item.event.description,
            item.event.location,
            '${item.event.date ?? ''} ${item.event.startTime ?? ''}',
          ].where((s) => s.trim().isNotEmpty).join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.eventCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.eventJoinIndividual),
          ),
          if (item.familyId != null)
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.eventJoinFamily),
            ),
        ],
      ),
    );
    if (family == null || !mounted || !item.active) return;
    await _run(
      () => widget.repository.registerForEvent(
        item.event.id,
        familyId: family ? item.familyId : null,
      ),
    );
  }

  Future<void> _leave({bool group = false}) async {
    final item = widget.item;
    final l10n = AppLocalizations.of(context);
    final label = group
        ? l10n.eventCancelGroup
        : item.creator
        ? l10n.eventDelete
        : l10n.eventLeave;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: Text(
          group
              ? l10n.eventCancelGroupConfirm
              : item.creator
              ? l10n.eventDeleteConfirm
              : l10n.eventLeaveConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.eventCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(label),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => group
          ? widget.repository.cancelEventGroup(
              item.event.id,
              item.registrationId!,
            )
          : item.creator
          ? widget.repository.deleteEvent(item.event.id)
          : widget.repository.leaveEvent(item.event.id),
    );
  }

  Widget _button(String label, VoidCallback? onPressed, {bool red = false}) =>
      FilledButton(
        onPressed: _busy ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: red ? const Color(0xFFE85B64) : communityPrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: const Size(58, 36),
          textStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11),
        ),
        child: Text(label, textAlign: TextAlign.center),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = widget.item;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: const Color(0xFFD9D9D9), width: 2.5),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            item.event.name,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              fontSize: 21,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              item.active ? l10n.eventActive : l10n.eventEnded,
              style: TextStyle(
                color: item.active ? communityPrimary : Colors.grey,
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: SizedBox(
                  width: 86,
                  height: 58,
                  child: ColoredBox(
                    color: const Color(0xFFE4F6D7),
                    child: item.event.imageUrl?.isNotEmpty == true
                        ? Image.network(
                            item.event.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.eventParticipants(
                        item.participantCount,
                        item.totalCapacity,
                      ),
                      style: const TextStyle(fontSize: 11),
                    ),
                    Text(
                      item.communityName,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                children: [
                  if (item.joined)
                    _button(
                      l10n.eventChat,
                      item.active && item.chatAvailable
                          ? () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => EventChatPage(
                                    item: item,
                                    repository: widget.repository,
                                  ),
                                ),
                              );
                              if (mounted) widget.onChanged();
                            }
                          : null,
                    ),
                  if (item.joined || item.creator)
                    _button(
                      item.creator ? l10n.eventDelete : l10n.eventLeave,
                      _leave,
                      red: true,
                    ),
                  if (!item.joined && !item.canCancelGroup)
                    _button(
                      !item.active
                          ? l10n.eventEnded
                          : item.event.availablePlaces == 0
                          ? l10n.eventFull
                          : l10n.eventJoin,
                      item.active && item.event.availablePlaces > 0
                          ? _join
                          : null,
                    ),
                ],
              ),
            ],
          ),
          if (item.canCancelGroup && item.registrationId != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy ? null : () => _leave(group: true),
                child: Text(
                  l10n.eventCancelGroup,
                  style: const TextStyle(
                    color: Color(0xFFE85B64),
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          if (_busy) const LinearProgressIndicator(color: communityPrimary),
        ],
      ),
    );
  }
}
