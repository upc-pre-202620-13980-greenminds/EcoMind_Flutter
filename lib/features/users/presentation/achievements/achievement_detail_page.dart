import 'package:ecomind_parents/core/widgets/screen_header.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_detail_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_message.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/medal_row.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class AchievementDetailPage extends StatelessWidget {
  const new({super.key, required this.viewModel, this.onShare});

  final AchievementDetailViewModel viewModel;
  final ValueChanged<Achievement>? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        ScreenHeader(title: l10n.achievementDetailTitle),
        Expanded(
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              final state = viewModel.state;
              if (state.error case final error?) {
                return AchievementMessage(
                  message: error == UsersError.notFound
                      ? l10n.achievementNotFound
                      : achievementErrorMessage(l10n, error),
                  onRetry: switch (error) {
                    UsersError.sessionExpired || UsersError.notFound => null,
                    _ => viewModel.load,
                  },
                );
              }
              final achievement = state.data;
              if (achievement == null) {
                return Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.loading,
                  ),
                );
              }
              return _buildDetail(context, achievement);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDetail(BuildContext context, Achievement achievement) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final requirement = _requirement(l10n, achievement);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        MedalRow(
          name: achievement.name,
          metric: achievement.metric,
          status: achievement.isEarned
              ? l10n.achievementEarned
              : l10n.achievementPending,
        ),
        if (!achievement.active)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              l10n.achievementArchived,
              style: TextStyle(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (achievement.description case final description?)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(description),
          ),
        if (requirement != null)
          _DetailField(label: l10n.achievementRequirement, value: requirement),
        if (achievement.awardedAt case final awardedAt?)
          _DetailField(
            label: l10n.achievementAwardDate,
            value: MaterialLocalizations.of(context)
                .formatFullDate(awardedAt.toLocal()),
          ),
        if (achievement.awardId != null && onShare != null)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: FilledButton.icon(
              onPressed: () => onShare!(achievement),
              icon: const Icon(Icons.share_outlined),
              label: Text(l10n.shareAchievement),
            ),
          ),
      ],
    );
  }

  String? _requirement(AppLocalizations l10n, Achievement achievement) {
    final target = achievement.target;
    final metric = achievement.metric;
    if (target == null || metric == null) return null;

    return switch (metric) {
      'COMPLETED_QUESTS' => l10n.achievementQuestTarget(target),
      'LONGEST_STREAK' => l10n.achievementStreakTarget(target),
      'ECOPOINTS' => l10n.achievementEcoPointsTarget(target),
      _ => l10n.achievementMetricTarget(
        metric.replaceAll('_', ' ').toLowerCase(),
        target,
      ),
    };
  }
}

class _DetailField extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Semantics(
            header: true,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}
