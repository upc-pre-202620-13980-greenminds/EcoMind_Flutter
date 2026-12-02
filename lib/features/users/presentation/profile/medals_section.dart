import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/features/users/domain/my_achievement.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/medal_row.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// The profile only shows a few earned medals
const int _medalsInProfile = 3;

class MedalsSection extends StatelessWidget {
  const new({
    super.key,
    required this.achievements,
    required this.isLoading,
    required this.failed,
    required this.onViewAll,
  });
  final List<MyAchievement> achievements;
  final bool isLoading;
  // If the medals fail to load, only the title stays on screen
  final bool failed;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.medalsTitle,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
            TextLink(
              text: l10n.achievementViewAll,
              semanticLabel: l10n.achievementViewAllLabel,
              color: colorScheme.onPrimaryContainer,
              onPressed: onViewAll,
            ),
          ],
        ),
        if (isLoading && achievements.isEmpty)
          Center(child: CircularProgressIndicator(semanticsLabel: l10n.loading))
        else if (failed && achievements.isEmpty)
          const SizedBox.shrink()
        else if (achievements.isEmpty)
          Text(
            l10n.medalsEmpty,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          for (final medal in achievements.take(_medalsInProfile))
            MedalRow(name: medal.name, metric: medal.metric),
      ],
    );
  }
}
