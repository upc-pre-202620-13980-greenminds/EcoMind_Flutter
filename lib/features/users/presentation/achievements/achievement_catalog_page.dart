import 'package:ecomind_parents/core/widgets/screen_header.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_catalog_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_message.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/medal_row.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class AchievementCatalogPage extends StatelessWidget {
  const new({super.key, required this.viewModel, required this.onOpenDetail});

  final AchievementCatalogViewModel viewModel;
  final ValueChanged<Achievement> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        ScreenHeader(title: l10n.medalsTitle),
        Expanded(
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              final state = viewModel.state;
              if (state.error case final error?) {
                return AchievementMessage(
                  message: achievementErrorMessage(l10n, error),
                  onRetry: error == UsersError.sessionExpired
                      ? null
                      : viewModel.load,
                );
              }
              final catalog = state.data;
              if (catalog == null) {
                return Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.loading,
                  ),
                );
              }
              return _buildCatalog(context, catalog);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCatalog(BuildContext context, List<Achievement> catalog) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final earned = catalog.where((entry) => entry.isEarned).toList();
    final pending = catalog.where((entry) => !entry.isEarned).toList();
    final showEarned = viewModel.category == AchievementCategory.earned;
    final entries = showEarned ? earned : pending;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<AchievementCategory>(
            segments: [
              ButtonSegment(
                value: AchievementCategory.earned,
                label: Text(
                  l10n.achievementEarnedCount(earned.length),
                  textAlign: TextAlign.center,
                ),
              ),
              ButtonSegment(
                value: AchievementCategory.pending,
                label: Text(
                  l10n.achievementPendingCount(pending.length),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            selected: {viewModel.category},
            onSelectionChanged: (selection) =>
                viewModel.select(selection.first),
            showSelectedIcon: false,
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              side: WidgetStatePropertyAll(
                BorderSide(color: colors.outlineVariant),
              ),
              textStyle: const WidgetStatePropertyAll(
                TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? colors.primaryContainer
                    : colors.surfaceContainerLow,
              ),
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? colors.onPrimaryContainer
                    : colors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: entries.isEmpty
                ? AchievementMessage(
                    message: showEarned
                        ? l10n.medalsEmpty
                        : l10n.achievementPendingEmpty,
                  )
                : ListView.builder(
                    key: PageStorageKey(viewModel.category),
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return MedalRow(
                        name: entry.name,
                        metric: entry.metric,
                        status: !entry.active
                            ? l10n.achievementArchived
                            : showEarned
                            ? l10n.achievementEarned
                            : l10n.achievementPending,
                        onTap: () => onOpenDetail(entry),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
