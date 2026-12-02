import 'dart:async';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/infrastructure/minigame_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_controller.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class CollectWastePage extends StatefulWidget {
  const CollectWastePage({
    super.key,
    required this.quest,
    required this.repository,
  });
  final Quest quest;
  final MinigameRepository repository;

  @override
  State<CollectWastePage> createState() => _CollectWastePageState();
}

class _CollectWastePageState extends State<CollectWastePage> {
  bool _closing = false;
  late final game = CollectWasteController(
    repository: widget.repository,
    questId: widget.quest.id,
    minigameId: widget.quest.minigameId,
  );

  @override
  void initState() {
    super.initState();
    game.addListener(_changed);
    unawaited(game.start());
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    if (game.phase == WastePhase.closed && !_closing) {
      _closing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  @override
  void dispose() {
    game.removeListener(_changed);
    game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = game.phase == WastePhase.loading;
    return PopScope(
      canPop: game.phase == WastePhase.closed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(game.back());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.minigameTitle),
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: busy ? null : game.back,
            icon: const Icon(Icons.chevron_left),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (busy)
                      Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: l.loading,
                        ),
                      ),
                    if (game.phase == WastePhase.unsupported)
                      Text(l.minigameUnavailable),
                    if (game.phase == WastePhase.playing) ...[
                      Text(l.minigameInstructions(game.minScore)),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          Text(
                            l.minigameTime(game.seconds),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            l.minigameScore(game.score),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _board(l),
                    ],
                    if (game.phase == WastePhase.result) ...[
                      Icon(
                        game.result!.successful!
                            ? Icons.emoji_events
                            : Icons.recycling,
                        size: 88,
                        color: const Color(0xff66b96d),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l.minigameResult,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.minigameScore(game.result!.score!),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      if (!game.result!.successful!)
                        Text(l.minigameUnsuccessful)
                      else if (game.reward == null) ...[
                        Text(
                          l.minigameRewardPending,
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: game.checkingReward
                              ? null
                              : game.checkReward,
                          child: Text(
                            game.checkingReward
                                ? l.loading
                                : l.minigameCheckReward,
                          ),
                        ),
                      ] else ...[
                        Text(
                          l.questsRewardPoints(game.reward!.ecopoints),
                          textAlign: TextAlign.center,
                        ),
                        if (game.reward!.gems > 0)
                          Text(
                            l.questsRewardGems(game.reward!.gems),
                            textAlign: TextAlign.center,
                          ),
                        if (game.reward!.ecopoints == 0)
                          Text(
                            l.minigameZeroReward,
                            textAlign: TextAlign.center,
                          ),
                      ],
                      const SizedBox(height: 24),
                      PillButton(
                        text: l.minigameReplay,
                        onPressed: game.replay,
                        enabled: !game.checkingReward,
                      ),
                    ],
                    if (game.phase == WastePhase.error) ...[
                      Text(
                        _errorText(l),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 16),
                      PillButton(text: l.questsRetry, onPressed: game.retry),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _errorText(AppLocalizations l) {
    final error = game.error;
    if (error is ApiException && error.statusCode == 401) {
      return l.minigameSessionExpired;
    }
    return switch (game.action) {
      WasteAction.start =>
        error is ApiException && error.statusCode == 409
            ? l.minigameActiveAttempt
            : l.minigameStartError,
      WasteAction.finish => l.minigameFinishError,
      WasteAction.cancel => l.minigameCancelError,
    };
  }

  Widget _board(AppLocalizations l) {
    final target = game.target;
    final labels = [l.minigameBottle, l.minigameCan, l.minigamePaper];
    const icons = ['🧴', '🥫', '📰'];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xff83caff),
        borderRadius: BorderRadius.circular(24),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 9,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemBuilder: (context, cell) {
          final active = cell == target.cell;
          return Material(
            color: active ? const Color(0xffbce7ff) : const Color(0xff3dadff),
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: active
                ? Semantics(
                    button: true,
                    label: labels[target.kind],
                    child: InkWell(
                      key: ValueKey('waste-${target.sequence}'),
                      onTap: () => game.collect(target),
                      child: Center(
                        child: ExcludeSemantics(
                          child: Text(
                            icons[target.kind],
                            style: const TextStyle(fontSize: 34),
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.expand(),
          );
        },
      ),
    );
  }
}
