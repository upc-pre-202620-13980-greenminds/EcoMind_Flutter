import 'package:ecomind_parents/core/widgets/empty_state_message.dart';
import 'package:ecomind_parents/core/widgets/screen_header.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/reward_date_range.dart';
import '../domain/reward_history.dart';
import '../domain/reward_history_repository.dart';
import 'reward_history_copy.dart';
import 'reward_history_view_model.dart';

class RewardHistoryPage extends StatefulWidget {
  /// This route owns [viewModel]. Supply a fresh instance for each visit.
  const RewardHistoryPage({
    super.key,
    required this.viewModel,
    this.onSessionExpired,
  });

  final RewardHistoryViewModel viewModel;

  /// Connects the sign-in action to the host's session flow.
  final VoidCallback? onSessionExpired;

  @override
  State<RewardHistoryPage> createState() => _RewardHistoryPageState();
}

class _RewardHistoryPageState extends State<RewardHistoryPage> {
  RewardHistoryViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final copy = RewardHistoryCopy(context);
    final range = _viewModel.range;
    final today = DateUtils.dateOnly(DateTime.now());
    final chosen = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1),
      lastDate: today,
      initialDateRange: DateTimeRange(start: range.start, end: range.end),
      helpText: copy.changeRange,
      saveText: copy.apply,
      confirmText: copy.apply,
    );
    if (!mounted || chosen == null) return;
    await _viewModel.applyRange(RewardDateRange(chosen.start, chosen.end));
  }

  @override
  Widget build(BuildContext context) {
    final copy = RewardHistoryCopy(context);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dateFormat = DateFormat.yMMMd(l10n.localeName);

    return Theme(
      data: theme.copyWith(
        colorScheme: colors.copyWith(
          primary: Color.lerp(colors.primary, colors.onPrimaryContainer, 0.12),
          onSurfaceVariant: Color.lerp(
            colors.onSurfaceVariant,
            colors.onSurface,
            0.20,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: colors.onPrimaryContainer,
          ),
        ),
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: copy.title),
              Expanded(
                child: ListenableBuilder(
                  listenable: _viewModel,
                  builder: (context, _) {
                    final range = _viewModel.range;
                    final items = _viewModel.items;

                    return CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 12,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 10,
                                  children: [
                                    Expanded(
                                      child: _DateCard(
                                        label: copy.from,
                                        date: dateFormat.format(range.start),
                                      ),
                                    ),
                                    Expanded(
                                      child: _DateCard(
                                        label: copy.to,
                                        date: dateFormat.format(range.end),
                                      ),
                                    ),
                                  ],
                                ),
                                OutlinedButton(
                                  onPressed:
                                      _viewModel.failure ==
                                          RewardHistoryFailure.sessionExpired
                                      ? null
                                      : _pickDates,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: colors.onPrimaryContainer,
                                    side: BorderSide(
                                      color: colors.outlineVariant,
                                    ),
                                    minimumSize: const Size(0, 48),
                                    textStyle: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  child: Text(copy.changeRange),
                                ),
                                if (_viewModel.hasCustomRange &&
                                    _viewModel.failure !=
                                        RewardHistoryFailure.sessionExpired)
                                  Align(
                                    child: TextButton(
                                      onPressed: _viewModel.resetRange,
                                      child: Text(copy.resetRange),
                                    ),
                                  ),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    copy.rewards,
                                    style: TextStyle(
                                      color: colors.onPrimaryContainer,
                                      fontFamily: 'Inter',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverList.builder(
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final entry = items[index];
                              return _RewardRow(
                                title: copy.source(entry.source.type),
                                date: dateFormat.format(
                                  entry.occurredAt.toLocal(),
                                ),
                                reward: entry.grantedReward,
                              );
                            },
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          sliver: SliverToBoxAdapter(
                            child: _buildStatus(copy, l10n),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(RewardHistoryCopy copy, AppLocalizations l10n) {
    if (_viewModel.isLoading) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: CircularProgressIndicator(semanticsLabel: l10n.loading),
        ),
      );
    }

    final failure = _viewModel.failure;
    if (failure != null) {
      final message = switch (failure) {
        RewardHistoryFailure.connection => l10n.errorConnection,
        RewardHistoryFailure.sessionExpired => l10n.questsSessionExpired,
        RewardHistoryFailure.forbidden => copy.forbidden,
        RewardHistoryFailure.invalidRange => copy.invalidRange,
        RewardHistoryFailure.unavailable => copy.unavailable,
      };
      return Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(message, textAlign: TextAlign.center),
          ),
          if (_viewModel.canRetry)
            TextButton(
              onPressed: _viewModel.retry,
              child: Text(l10n.questsRetry),
            ),
          if (failure == RewardHistoryFailure.sessionExpired &&
              widget.onSessionExpired != null)
            TextButton(
              onPressed: widget.onSessionExpired,
              child: Text(l10n.signInButton),
            ),
        ],
      );
    }

    if (_viewModel.items.isEmpty && !_viewModel.hasNext) {
      return Semantics(
        liveRegion: true,
        child: EmptyStateMessage(
          title: _viewModel.hasCustomRange ? copy.noResults : copy.empty,
          message: copy.emptyMessage,
        ),
      );
    }

    if (_viewModel.hasNext) {
      return Center(
        child: TextButton(
          onPressed: _viewModel.loadMore,
          child: Text(copy.loadMore),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({required this.label, required this.date});

  final String label;
  final String date;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontFamily: 'Inter',
                  fontSize: 12,
                ),
              ),
              Text(
                date,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({
    required this.title,
    required this.date,
    required this.reward,
  });

  final String title;
  final String date;
  final RewardAmount reward;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(
      color: colors.onPrimaryContainer,
      fontFamily: 'Inter',
      fontSize: 13,
      fontWeight: FontWeight.w700,
    );

    return Column(
      children: [
        MergeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 75),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          date,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontFamily: 'Inter',
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    flex: 2,
                    fit: FlexFit.tight,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 3,
                      children: [
                        if (reward.ecopoints != 0 || reward.gems == 0)
                          Text(
                            _withSign(
                              reward.ecopoints,
                              l10n.questsRewardPoints(reward.ecopoints),
                            ),
                            style: style,
                            textAlign: TextAlign.end,
                          ),
                        if (reward.gems != 0)
                          Text(
                            _withSign(
                              reward.gems,
                              l10n.questsRewardGems(reward.gems),
                            ),
                            style: style,
                            textAlign: TextAlign.end,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Divider(height: 1, color: colors.outlineVariant),
      ],
    );
  }

  String _withSign(int amount, String label) => amount > 0 ? '+$label' : label;
}
