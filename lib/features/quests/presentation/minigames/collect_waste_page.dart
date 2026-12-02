import 'dart:async';

import 'package:ecomind_parents/features/quests/domain/quest_exception.dart';
import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_state.dart';

import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class CollectWastePage extends StatefulWidget {
  const CollectWastePage({super.key, required this.viewModel});
  final CollectWasteViewModel viewModel;

  @override
  State<CollectWastePage> createState() => _CollectWastePageState();
}

class _CollectWastePageState extends State<CollectWastePage> {
  bool _closing = false;
  late final game = widget.viewModel;

  @override
  void initState() {
    super.initState();
    game.addListener(_changed);
    unawaited(game.start());
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    if (game.state.phase == WastePhase.closed && !_closing) {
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
    final busy = game.state.phase == WastePhase.loading;
    final completed =
        game.state.phase == WastePhase.result &&
        game.state.result?.successful == true;
    return PopScope(
      canPop: game.state.phase == WastePhase.closed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(game.back());
      },
      child: completed
          ? _completion(l)
          : Scaffold(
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
                          if (game.state.phase == WastePhase.unsupported)
                            Text(l.minigameUnavailable),
                          if (game.state.phase == WastePhase.playing) ...[
                            Text(l.minigameInstructions(game.state.minScore)),
                            const SizedBox(height: 16),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                Text(
                                  l.minigameTime(game.state.seconds),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(
                                  l.minigameScore(game.state.score),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _board(l),
                          ],
                          if (game.state.phase == WastePhase.result) ...[
                            Text(
                              l.minigameResult,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l.minigameScore(game.state.result!.score!),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            Text(l.minigameUnsuccessful),
                            const SizedBox(height: 24),
                            PillButton(
                              text: l.minigameReplay,
                              onPressed: game.replay,
                              buttonHeight: 58,
                              faceColor: const Color(0xff3dadff),
                              shadowColor: const Color(0xff496be7),
                            ),
                          ],
                          if (game.state.phase == WastePhase.error) ...[
                            Text(
                              _errorText(l),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 16),
                            PillButton(
                              text: l.questsRetry,
                              onPressed: game.retry,
                            ),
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

  Widget _completion(AppLocalizations l) {
    final reward = game.state.reward;
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.fromLTRB(28, 0, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: game.back,
                icon: const Icon(Icons.chevron_left, size: 32),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.questsCelebration,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 24),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 520),
                        curve: Curves.fastOutSlowIn,
                        builder: (context, value, child) => Opacity(
                          opacity: value,
                          child: Transform.rotate(
                            angle: -.05236 * (1 - value),
                            child: Transform.scale(
                              scale: .82 + .18 * value,
                              child: child,
                            ),
                          ),
                        ),
                        child: Image.asset(
                          'assets/quests/img_quest_completed.png',
                          width: 240,
                          height: 240,
                          excludeFromSemantics: true,
                        ),
                      ),
                      if (reward != null) ...[
                        Text(
                          l.minigameConfirmedReward(reward.ecopoints),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xff69a44e),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (reward.gems > 0)
                          Text(
                            '+${l.questsRewardGems(reward.gems)}',
                            textAlign: TextAlign.center,
                          ),
                      ],
                      Text(
                        l.minigameScore(game.state.result!.score!),
                        textAlign: TextAlign.center,
                      ),
                      if (reward == null) ...[
                        Text(
                          l.minigameRewardPending,
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: game.state.checkingReward
                              ? null
                              : game.checkReward,
                          child: Text(
                            game.state.checkingReward
                                ? l.loading
                                : l.minigameCheckReward,
                          ),
                        ),
                      ] else if (reward.ecopoints == 0)
                        Text(l.minigameZeroReward, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
            PillButton(
              text: l.minigameReplay,
              onPressed: game.replay,
              enabled: !game.state.checkingReward,
              buttonHeight: 58,
              faceColor: const Color(0xff66d575),
              shadowColor: const Color(0xff159e67),
            ),
          ],
        ),
      ),
    );
  }

  String _errorText(AppLocalizations l) {
    final error = game.state.error;
    if (error == QuestError.sessionExpired) {
      return l.minigameSessionExpired;
    }
    return switch (game.state.action) {
      WasteAction.start =>
        error == QuestError.conflict
            ? l.minigameActiveAttempt
            : l.minigameStartError,
      WasteAction.finish => l.minigameFinishError,
      WasteAction.cancel => l.minigameCancelError,
    };
  }

  Widget _board(AppLocalizations l) {
    final target = game.state.target;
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
