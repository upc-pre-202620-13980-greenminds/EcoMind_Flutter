import 'package:ecomind_parents/core/widgets/screen_header.dart';
import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/gamification_progress.dart';
import 'gamification_summary_state.dart';
import 'gamification_summary_strings.dart';
import 'gamification_summary_view_model.dart';

class GamificationSummaryPage extends StatefulWidget {
  const GamificationSummaryPage({
    super.key,
    required this.viewModel,
    required this.onSessionExpired,
    this.topBar,
    this.onOpenRewards,
    this.onOpenCatalog,
    this.onOpenGroups,
  });

  // Owned and disposed by the route's caller.
  final GamificationSummaryViewModel viewModel;
  final VoidCallback onSessionExpired;
  final Widget? topBar;
  final VoidCallback? onOpenRewards;
  final VoidCallback? onOpenCatalog;
  final VoidCallback? onOpenGroups;

  @override
  State<GamificationSummaryPage> createState() =>
      _GamificationSummaryPageState();
}

class _GamificationSummaryPageState extends State<GamificationSummaryPage> {
  bool _isVisible = false;
  bool _reportedExpiry = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onStateChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isVisible = ModalRoute.isCurrentOf(context) ?? true;
    if (isVisible && !_isVisible) _loadAfterFrame();
    _isVisible = isVisible;
  }

  @override
  void didUpdateWidget(covariant GamificationSummaryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.viewModel == oldWidget.viewModel) return;
    oldWidget.viewModel.removeListener(_onStateChanged);
    widget.viewModel.addListener(_onStateChanged);
    _reportedExpiry = false;
    if (_isVisible) _loadAfterFrame();
  }

  void _loadAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isVisible) widget.viewModel.load();
    });
  }

  void _onStateChanged() {
    if (widget.viewModel.state.status !=
            GamificationSummaryStatus.sessionExpired ||
        _reportedExpiry) {
      return;
    }
    _reportedExpiry = true;
    widget.onSessionExpired();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onStateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = GamificationSummaryStrings(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ?widget.topBar,
            _SummaryHeader(title: strings.title),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.viewModel,
                builder: (context, _) => _SummaryBody(
                  state: widget.viewModel.state,
                  onRetry: widget.viewModel.load,
                  strings: strings,
                  destinations: [
                    if (widget.onOpenRewards case final open?)
                      (
                        l10n.gamificationRewardLink,
                        Icons.receipt_long_outlined,
                        open,
                      ),
                    if (widget.onOpenCatalog case final open?)
                      (l10n.medalsTitle, Icons.emoji_events_outlined, open),
                    if (widget.onOpenGroups case final open?)
                      (
                        l10n.gamificationGroupsLink,
                        Icons.groups_outlined,
                        open,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = colors.brightness == Brightness.light
        ? Color.lerp(colors.primary, colors.onPrimaryContainer, 0.1)!
        : colors.primary;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >=
            180 * MediaQuery.textScalerOf(context).scale(1)) {
          return Theme(
            data: theme.copyWith(colorScheme: colors.copyWith(primary: ink)),
            child: ScreenHeader(title: title),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BackButton(color: ink),
              ),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: ink,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryBody extends StatelessWidget {
  const _SummaryBody({
    required this.state,
    required this.onRetry,
    required this.strings,
    required this.destinations,
  });

  final List<(String, IconData, VoidCallback)> destinations;
  final GamificationSummaryState state;
  final VoidCallback onRetry;
  final GamificationSummaryStrings strings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final isLoading = state.status == GamificationSummaryStatus.loading;
    final hasError = state.status == GamificationSummaryStatus.failed;
    final progress = state.progress;
    if (isLoading && progress == null) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (state.status == GamificationSummaryStatus.sessionExpired)
          Semantics(liveRegion: true, child: Text(l10n.questsSessionExpired)),
        if (isLoading) LinearProgressIndicator(semanticsLabel: l10n.loading),
        if (hasError) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              progress == null ? strings.loadFailed : strings.refreshFailed,
              style: TextStyle(color: colors.error),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextLink(
              text: l10n.profileTryAgain,
              onPressed: onRetry,
              color: colors.onPrimaryContainer,
            ),
          ),
        ],
        if (progress != null) ...[
          Semantics(
            header: true,
            child: Text(
              strings.section,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ProgressCard(progress: progress, strings: strings),
          if (progress.hasNoActivity)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(strings.noActivity),
            ),
        ],
        if (destinations.isNotEmpty) const SizedBox(height: 12),
        for (final (label, icon, open) in destinations)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon),
            title: Text(label),
            trailing: const Icon(Icons.chevron_right),
            onTap: open,
          ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress, required this.strings});

  final GamificationProgress progress;
  final GamificationSummaryStrings strings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final dates = DateFormat.yMMMd(l10n.localeName);
    final rows = [
      _ProgressRow(
        label: l10n.profileStatEcopoints,
        detail: strings.balance,
        value: progress.totalEcopoints.toString(),
      ),
      _ProgressRow(
        label: strings.currentStreak,
        detail: strings.consecutiveDays,
        value: strings.days(progress.currentStreak),
      ),
      _ProgressRow(
        label: strings.longestStreak,
        detail: strings.personalBest,
        value: strings.days(progress.longestStreak),
      ),
      if (progress.nextWeeklyBonus case final bonus?)
        _ProgressRow(
          label: l10n.gamificationNextWeeklyBonus,
          detail: l10n.gamificationWeeklyBonusProgress(
            bonus.requiredStreakDays,
            bonus.activityDaysRemaining,
          ),
          value: l10n.gamificationWeeklyBonusAmount(bonus.ecopoints),
        )
      else if (progress.weeklyBonusPending)
        _ProgressRow(
          label: l10n.gamificationNextWeeklyBonus,
          value: l10n.gamificationWeeklyBonusPending,
        ),
      if (progress.lastActivityDate case final date?)
        _ProgressRow(label: strings.lastActivity, value: dates.format(date)),
      if (progress.lastProtectedDate case final date?)
        _ProgressRow(
          label: strings.lastProtectedDay,
          value: dates.format(date),
        ),
    ];

    return Card.outlined(
      color: colors.surfaceContainerLow,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            for (var index = 0; index < rows.length; index++) ...[
              if (index > 0)
                Divider(height: 1, thickness: 1, color: colors.outlineVariant),
              rows[index],
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final detailColor = Color.lerp(
      colors.onSurface,
      colors.onSurfaceVariant,
      0.65,
    );
    final labelBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        if (detail case final text?)
          Text(text, style: TextStyle(fontSize: 12, color: detailColor)),
      ],
    );
    final valueStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: colors.onPrimaryContainer,
    );

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: 'Inter'),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth <
                  250 * MediaQuery.textScalerOf(context).scale(1)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    labelBlock,
                    Text(value, style: valueStyle),
                  ],
                );
              }
              return Row(
                spacing: 12,
                children: [
                  Expanded(flex: 3, child: labelBlock),
                  Expanded(
                    flex: 2,
                    child: Text(
                      value,
                      style: valueStyle,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
