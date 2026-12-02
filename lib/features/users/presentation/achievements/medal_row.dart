import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class _MedalIcon extends StatelessWidget {
  const new({required this.metric});

  final String? metric;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color) = switch (metric) {
      'COMPLETED_QUESTS' => (Icons.water_drop_outlined, colors.tertiary),
      'LONGEST_STREAK' => (Icons.lightbulb_outline, colors.onPrimaryContainer),
      _ => (Icons.emoji_events_outlined, colors.primary),
    };
    return ExcludeSemantics(child: Icon(icon, size: 32, color: color));
  }
}

class MedalRow extends StatelessWidget {
  const new({
    super.key,
    required this.name,
    this.metric,
    this.status,
    this.onTap,
  });

  final String name;
  final String? metric;
  final String? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Semantics(
          button: onTap != null,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  spacing: 12,
                  children: [
                    _MedalIcon(metric: metric),
                    Expanded(
                      flex: 3,
                      child: Text(
                        name.isEmpty
                            ? AppLocalizations.of(context).achievementUntitled
                            : name,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    if (status case final status?)
                      Flexible(
                        flex: 2,
                        child: Text(
                          status,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    if (onTap != null)
                      ExcludeSemantics(
                        child: Icon(
                          Icons.chevron_right,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Divider(height: 1, thickness: 1, color: colors.outlineVariant),
      ],
    );
  }
}
