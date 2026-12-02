import 'dart:async';
import 'dart:io';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/gamification/domain/ranking.dart';
import 'package:ecomind_parents/features/gamification/infrastructure/ranking_repository.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RankingPage extends StatefulWidget {
  const RankingPage({
    super.key,
    required this.repository,
    required this.isActive,
    required this.onSignIn,
    this.onOpenProgress,
    this.onChooseLocality,
  });

  final RankingRepository repository;
  final bool isActive;
  final VoidCallback onSignIn;
  final VoidCallback? onOpenProgress;
  final VoidCallback? onChooseLocality;

  @override
  State<RankingPage> createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> with WidgetsBindingObserver {
  RankingType _type = RankingType.local;
  RankingPeriod _period = RankingPeriod.weekly;
  Ranking? _ranking;
  Object? _error;
  bool _loading = true;
  bool _requestPending = false;
  int _requestId = 0;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.isActive) {
      _load();
      _startRefresh();
    }
  }

  @override
  void didUpdateWidget(covariant RankingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive == widget.isActive) return;
    if (widget.isActive) {
      _load();
      _startRefresh();
    } else {
      _pause();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.isActive) {
      _load();
      _startRefresh();
    } else {
      _pause();
    }
  }

  void _startRefresh() {
    _refresh?.cancel();
    _refresh = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_type == RankingType.families &&
          !_requestPending &&
          _ranking?.hasRecentActivity == true) {
        _load(showLoading: false);
      }
    });
  }

  void _pause() {
    _refresh?.cancel();
    _requestId++;
    _requestPending = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pause();
    super.dispose();
  }

  Future<void> _load({bool showLoading = true}) async {
    final request = ++_requestId;
    _requestPending = true;
    if (showLoading) {
      setState(() {
        _loading = true;
        _ranking = null;
        _error = null;
      });
    }
    try {
      final ranking = await widget.repository.load(_type, _period);
      if (!mounted || request != _requestId) return;
      setState(() {
        _ranking = ranking;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _requestId) return;
      setState(() {
        _error = error;
        _ranking = null;
        _loading = false;
      });
    } finally {
      if (request == _requestId) _requestPending = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ranking = _ranking;
    final error = _error;
    final locked = ranking?.hasRecentActivity == false;
    final sessionExpired =
        error is ApiException && error.statusCode == HttpStatus.unauthorized;
    final format = NumberFormat.decimalPattern(l10n.localeName);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550),
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.navRanking,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!sessionExpired && widget.onOpenProgress != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.insights_outlined),
                    onPressed: widget.onOpenProgress,
                    label: Text(l10n.gamificationProgressLink),
                  ),
                ),
              if (!locked && !sessionExpired) ...[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: _RankingChoices(
                    options: RankingType.values,
                    selected: _type,
                    label: (value) => _typeLabel(l10n, value),
                    onSelected: (value) {
                      if (value == _type) return;
                      _type = value;
                      _load();
                    },
                    filled: true,
                  ),
                ),
                const SizedBox(height: 6),
                _RankingChoices(
                  options: RankingPeriod.values,
                  selected: _period,
                  label: (value) => _periodLabel(l10n, value),
                  onSelected: (value) {
                    if (value == _period) return;
                    _period = value;
                    _load();
                  },
                ),
                const SizedBox(height: 12),
              ],
              if (_loading)
                _RankingLoading(label: l10n.rankingLoading)
              else if (locked)
                _RankingMessage(
                  title: l10n.rankingLocked,
                  detail: l10n.rankingLockedDescription,
                )
              else if (sessionExpired)
                _RankingMessage(
                  title: l10n.rankingSessionRequired,
                  action: widget.onSignIn,
                  actionLabel: l10n.signInButton,
                )
              else if (error != null)
                _RankingMessage(
                  title: l10n.rankingLoadFailed,
                  detail: l10n.rankingLoadFailedDescription,
                  action: _load,
                  actionLabel: l10n.rankingRetry,
                )
              else if (ranking?.needsLocality == true)
                _RankingMessage(
                  title: l10n.rankingLocalityRequired,
                  detail: l10n.rankingLocalityDescription,
                  action: widget.onChooseLocality,
                  actionLabel: l10n.rankingChooseLocality,
                )
              else if (ranking != null && ranking.entries.isEmpty)
                _RankingMessage(title: l10n.rankingEmpty)
              else if (ranking != null) ...[
                _PositionCard(
                  label: _type == RankingType.families
                      ? l10n.rankingYourFamily
                      : l10n.rankingYourPosition,
                  value: ranking.currentEntry != null
                      ? l10n.rankingPosition(
                          format.format(ranking.currentEntry!.position),
                          format.format(ranking.currentEntry!.ecopoints),
                        )
                      : l10n.rankingNoPosition,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.rankingTopForPeriod(_periodHeading(l10n, _period)),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    Text(
                      l10n.rankingEcopoints,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final entry in ranking.entries)
                  _RankingRow(
                    position: format.format(entry.position),
                    name: entry.isCurrent && _type != RankingType.families
                        ? l10n.rankingCurrentName(entry.name)
                        : entry.name,
                    ecopoints: format.format(entry.ecopoints),
                    isCurrent: entry.isCurrent,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _typeLabel(AppLocalizations l10n, RankingType type) => switch (type) {
    RankingType.local => l10n.rankingLocal,
    RankingType.global => l10n.rankingGlobal,
    RankingType.friends => l10n.rankingFriends,
    RankingType.families => l10n.rankingFamilies,
  };

  String _periodLabel(AppLocalizations l10n, RankingPeriod period) =>
      switch (period) {
        RankingPeriod.daily => l10n.rankingDaily,
        RankingPeriod.weekly => l10n.rankingWeekly,
        RankingPeriod.monthly => l10n.rankingMonthly,
        RankingPeriod.allTime => l10n.rankingAllTime,
      };
  String _periodHeading(AppLocalizations l10n, RankingPeriod period) =>
      switch (period) {
        RankingPeriod.daily => l10n.rankingToday,
        RankingPeriod.weekly => l10n.rankingThisWeek,
        RankingPeriod.monthly => l10n.rankingThisMonth,
        RankingPeriod.allTime => l10n.rankingAllTime,
      };
}

class _RankingChoices<T> extends StatelessWidget {
  const _RankingChoices({
    required this.options,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.filled = false,
  });

  final List<T> options;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(12);
          final count = constraints.maxWidth >= 300 && textScale <= 14 ? 4 : 2;
          const gap = 4.0;
          final width = (constraints.maxWidth - gap * (count - 1)) / count;
          return Wrap(
            spacing: gap,
            children: [
              for (final option in options)
                SizedBox(
                  width: width,
                  child: Semantics(
                    selected: option == selected,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => onSelected(option),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 36),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: option == selected
                                ? filled
                                      ? colors.primary
                                      : colors.primaryContainer
                                : colors.surfaceContainerLow,
                            border: filled
                                ? null
                                : Border.all(
                                    color: option == selected
                                        ? colors.primary
                                        : colors.outlineVariant,
                                  ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            label(option),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: option == selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: option == selected
                                  ? filled
                                        ? colors.onPrimary
                                        : colors.onPrimaryContainer
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RankingLoading extends StatelessWidget {
  const _RankingLoading({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        _RankingMessage(title: label),
        for (var index = 0; index < 3; index++)
          Container(
            height: 38,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}

class _RankingMessage extends StatelessWidget {
  const _RankingMessage({
    required this.title,
    this.detail,
    this.action,
    this.actionLabel,
  });

  final String title;
  final String? detail;
  final VoidCallback? action;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 54, 16, 24),
      child: Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 8),
            Text(detail!, textAlign: TextAlign.center),
          ],
          if (action != null) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: action, child: Text(actionLabel!)),
            ),
          ],
        ],
      ),
    );
  }
}

class _PositionCard extends StatelessWidget {
  const _PositionCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({
    required this.position,
    required this.name,
    required this.ecopoints,
    required this.isCurrent,
  });

  final String position;
  final String name;
  final String ecopoints;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: isCurrent ? colors.primaryContainer : null,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                child: Text(
                  position,
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
              ),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                ecopoints,
                style: TextStyle(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: colors.outlineVariant),
      ],
    );
  }
}
