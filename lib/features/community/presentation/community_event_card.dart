import 'dart:async';

import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/event_participation.dart';
import '../community_view_model_factory.dart';
import 'event_actions_view_model.dart';
import 'community_widgets.dart';
import 'event_chat_page.dart';
import 'event_participation_dialog.dart';
import 'event_joined_dialog.dart';

class CommunityEventCard extends StatefulWidget {
  const CommunityEventCard({
    super.key,
    required this.item,
    required this.viewModels,
    required this.onChanged,
  });

  final EventParticipation item;
  final CommunityViewModelFactory viewModels;
  final VoidCallback onChanged;

  @override
  State<CommunityEventCard> createState() => _CommunityEventCardState();
}

class _CommunityEventCardState extends State<CommunityEventCard> {
  Timer? _clock;
  late final EventActionsViewModel _vm = widget.viewModels.eventActions();
  bool get _busy => _vm.busy;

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
    _vm.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<bool> Function() operation, {
    Future<void> Function()? onSuccess,
  }) async {
    final success = await operation();
    if (!mounted) return;
    if (success) {
      await onSuccess?.call();
      if (mounted) widget.onChanged();
    } else if (_vm.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(communityError(_vm.error))));
      widget.onChanged();
    }
  }

  Future<void> _join() async {
    final item = widget.item;
    final family = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) => EventParticipationDialog(item: item),
    );
    if (family == null || !mounted || !item.active) return;
    await _run(
      () => _vm.join(item, asFamily: family),
      onSuccess: () => showDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.3),
        builder: (context) => EventJoinedDialog(asFamily: family),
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
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) => EventParticipationDialog(
        item: item,
        confirmLabel: label,
        confirmation: group
            ? l10n.eventCancelGroupConfirm
            : item.creator
            ? l10n.eventDeleteConfirm
            : l10n.eventLeaveConfirm,
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() => _vm.leave(item, group: group));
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
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _vm, builder: _buildCard);

  Widget _buildCard(BuildContext context, Widget? child) {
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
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
                  Text(
                    item.active ? l10n.eventActive : l10n.eventEnded,
                    style: TextStyle(
                      color: item.active ? communityPrimary : Colors.grey,
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (item.joined)
                    _button(
                      l10n.eventChat,
                      item.active && item.chatAvailable
                          ? () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => EventChatPage(
                                    viewModel: widget.viewModels.chat(item),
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
