import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/community.dart';
import 'community_widgets.dart';

class CommunityGoalCard extends StatelessWidget {
  const CommunityGoalCard({super.key, required this.goal});

  final CommunityGoal? goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x30000000),
                  blurRadius: 7,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: ExpansionTile(
              minTileHeight: 40,
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 7,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              shape: const Border(),
              collapsedShape: const Border(),
              iconColor: communityGoalGreen,
              collapsedIconColor: communityGoalGreen,
              title: Text(
                goal?.title ?? l10n.communityNoGoal,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: communityGoalGreen,
                ),
              ),
              children: [
                if (goal == null)
                  Text(l10n.communityGoalHint)
                else ...[
                  LinearProgressIndicator(
                    value: goal!.fraction,
                    color: communityPrimary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.communityGoalProgress(goal!.progress, goal!.target),
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 38,
          child: Image.asset(
            'assets/images/world_peeking.png',
            width: 68,
            height: 27,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }
}
