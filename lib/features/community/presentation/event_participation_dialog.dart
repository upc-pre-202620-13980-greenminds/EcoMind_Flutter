import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/event_participation.dart';
import 'community_widgets.dart';

class EventParticipationDialog extends StatelessWidget {
  const EventParticipationDialog({
    super.key,
    required this.item,
    this.confirmation,
    this.confirmLabel,
  });

  final EventParticipation item;
  final String? confirmation;
  final String? confirmLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final joining = confirmation == null;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateTime.tryParse(item.event.date ?? '');
    final time = DateTime.tryParse('2000-01-01T${item.event.startTime ?? ''}');
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? const Color(0xFFE4F5DA)
          : colors.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Semantics(
                      header: true,
                      child: Text(
                        joining ? item.event.name : confirmLabel!,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: joining
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 6,
                          children: [
                            Text(
                              l10n.eventParticipantLimit(
                                item.participantCount,
                                item.totalCapacity,
                              ),
                              style: _detailStyle,
                            ),
                            _detail(
                              l10n.eventCreator,
                              item.creatorName.trim().isEmpty
                                  ? l10n.communityCreatorUnavailable
                                  : item.creatorName,
                            ),
                            _detail(
                              l10n.eventDescription,
                              item.event.description.trim().isEmpty
                                  ? l10n.communityNoDescription
                                  : item.event.description,
                            ),
                            if (date != null || time != null)
                              Wrap(
                                spacing: 24,
                                runSpacing: 6,
                                children: [
                                  if (date != null)
                                    _detail(
                                      l10n.eventDate,
                                      DateFormat.yMd(locale).format(date),
                                    ),
                                  if (time != null)
                                    _detail(
                                      l10n.eventTime,
                                      DateFormat.jm(locale).format(time),
                                    ),
                                ],
                              ),
                            if (item.event.location.trim().isNotEmpty)
                              _detail(l10n.eventAddress, item.event.location),
                          ],
                        )
                      : Text(confirmation!, style: _detailStyle),
                ),
                const SizedBox(height: 10),
                FractionallySizedBox(
                  widthFactor: joining ? 0.56 : 0.68,
                  child: Column(
                    children: [
                      if (joining) ...[
                        _action(
                          l10n.eventJoinIndividual,
                          communityPrimary,
                          item.active
                              ? () => Navigator.pop(context, false)
                              : null,
                        ),
                        const SizedBox(height: 4),
                        _action(
                          l10n.eventJoinFamily,
                          const Color(0xFF329FA5),
                          item.familyId != null && item.active
                              ? () => Navigator.pop(context, true)
                              : null,
                        ),
                      ] else ...[
                        _action(
                          confirmLabel!,
                          const Color(0xFFD95858),
                          () => Navigator.pop(context, true),
                        ),
                        const SizedBox(height: 4),
                        _action(
                          l10n.eventCancel,
                          communityPrimary,
                          () => Navigator.pop(context, false),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _detailStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  Widget _detail(String label, String value) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$label: '),
        TextSpan(text: value),
      ],
    ),
    style: _detailStyle,
  );

  Widget _action(String label, Color color, VoidCallback? onPressed) =>
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFCED5CA),
            disabledForegroundColor: const Color(0xFF788273),
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          child: Text(label, textAlign: TextAlign.center),
        ),
      );
}
