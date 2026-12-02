import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../application/get_minigame_use_case.dart';
import '../../application/start_minigame_attempt_use_case.dart';
import '../../application/finish_minigame_attempt_use_case.dart';
import '../../application/cancel_minigame_attempt_use_case.dart';
import '../../application/get_minigame_reward_use_case.dart';
import '../../domain/collect_waste_round.dart';
import '../../domain/minigame.dart';
import '../../domain/quest.dart';
import '../../domain/quest_exception.dart';
import '../quest_load_state.dart';
import 'collect_waste_state.dart';

class CollectWasteViewModel extends ChangeNotifier {
  CollectWasteViewModel({
    required this.quest,
    required this.getMinigame,
    required this.startAttempt,
    required this.finishAttempt,
    required this.cancelAttempt,
    required this.getReward,
    Random? random,
    int Function()? elapsedMilliseconds,
  }) : _random = random ?? Random(),
       _elapsed = elapsedMilliseconds {
    _clock.start();
  }
  final Quest quest;
  final GetMinigameUseCase getMinigame;
  final StartMinigameAttemptUseCase startAttempt;
  final FinishMinigameAttemptUseCase finishAttempt;
  final CancelMinigameAttemptUseCase cancelAttempt;
  final GetMinigameRewardUseCase getReward;
  final Random _random;
  final int Function()? _elapsed;
  final _clock = Stopwatch();
  Timer? _timer;
  CollectWasteRound? _round;
  bool _disposed = false, _checkingReward = false;
  int? _attemptId, _finishedScore;
  MinigameAttempt? _result;
  MinigameReward? _reward;
  WastePhase _phase = WastePhase.loading;
  WasteAction _action = WasteAction.start;
  QuestError? _error;
  int get _now => _elapsed?.call() ?? _clock.elapsedMilliseconds;
  CollectWasteState get state => CollectWasteState(
    phase: _phase,
    action: _action,
    error: _error,
    target: _round?.target ?? const WasteTarget(0, 0, 0),
    seconds: _round?.seconds ?? 20,
    score: _round?.score ?? 0,
    minScore: _round?.minScore ?? 0,
    result: _result,
    reward: _reward,
    checkingReward: _checkingReward,
  );
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _run(
    WasteAction action,
    Future<void> Function() operation,
  ) async {
    if (_disposed) return;
    _action = action;
    _phase = WastePhase.loading;
    _error = null;
    _notify();
    try {
      await operation();
    } catch (error) {
      if (_disposed) return;
      _error = questErrorFor(error);
      _phase = WastePhase.error;
    }
    _notify();
  }

  Future<void> start() => _run(WasteAction.start, () async {
    final gameId = quest.minigameId;
    if (gameId == null) {
      _phase = WastePhase.unsupported;
      return;
    }
    final game = await getMinigame.execute(gameId);
    if (_disposed) return;
    if (!game.isCollectWaste) {
      _phase = WastePhase.unsupported;
      return;
    }
    final attempt = await startAttempt.execute(quest.id, gameId);
    if (_disposed) return;
    _attemptId = attempt.id;
    _result = null;
    _reward = null;
    _finishedScore = null;
    _round = CollectWasteRound(
      startedAt: _now,
      minScore: game.minScore!,
      random: _random,
    );
    _phase = WastePhase.playing;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => tick());
  });
  void collect(WasteTarget target) {
    if (_phase == WastePhase.playing && _round!.collect(target, _now)) {
      _notify();
    }
  }

  void tick() {
    if (_disposed || _phase != WastePhase.playing) return;
    if (_round!.tick(_now)) {
      _timer?.cancel();
      _finishedScore = _round!.score;
      unawaited(_finish());
    } else {
      _notify();
    }
  }

  Future<void> _finish() => _run(WasteAction.finish, () async {
    final completed = await finishAttempt.execute(
      _attemptId!,
      quest.minigameId!,
      _finishedScore!,
    );
    if (_disposed) return;
    if (completed.status != 'COMPLETED' ||
        completed.score == null ||
        completed.successful == null) {
      throw const QuestException(QuestError.invalidState);
    }
    _result = completed;
    _phase = WastePhase.result;
    if (completed.successful == true) unawaited(checkReward());
  });
  Future<void> checkReward() async {
    if (_disposed ||
        _checkingReward ||
        _result?.successful != true ||
        _reward != null) {
      return;
    }
    final result = _result!;
    _checkingReward = true;
    _notify();
    try {
      final confirmed = await getReward.execute(result);
      if (!_disposed && _result == result) _reward = confirmed;
    } catch (_) {
      /* A reward lookup cannot invalidate a recorded result. */
    } finally {
      _checkingReward = false;
      _notify();
    }
  }

  Future<void> retry() async {
    if (_phase != WastePhase.error) return;
    switch (_action) {
      case WasteAction.start:
        await start();
      case WasteAction.finish:
        await _finish();
      case WasteAction.cancel:
        await _cancel();
    }
  }

  Future<void> replay() async {
    if (_phase == WastePhase.result && !_checkingReward) await start();
  }

  Future<void> _cancel() => _run(WasteAction.cancel, () async {
    await cancelAttempt.execute(_attemptId!, quest.minigameId!);
    _phase = WastePhase.closed;
  });
  Future<void> back() async {
    if (_phase == WastePhase.loading || _phase == WastePhase.closed) return;
    _timer?.cancel();
    if (_finishedScore != null && _result == null) {
      await _finish();
      if (_phase != WastePhase.result) return;
    } else if (_attemptId != null && _result == null) {
      await _cancel();
      return;
    }
    _phase = WastePhase.closed;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _clock.stop();
    super.dispose();
  }
}
