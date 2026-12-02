import 'dart:async';
import 'dart:math';

import 'package:ecomind_parents/features/quests/domain/minigame.dart';
import 'package:ecomind_parents/features/quests/infrastructure/minigame_repository.dart';
import 'package:flutter/foundation.dart';

enum WastePhase { loading, playing, result, unsupported, error, closed }

enum WasteAction { start, finish, cancel }

class WasteTarget {
  const WasteTarget(this.sequence, this.cell, this.kind);
  final int sequence;
  final int cell;
  final int kind;
}

class CollectWasteController extends ChangeNotifier {
  CollectWasteController({
    required this.repository,
    required this.questId,
    required this.minigameId,
    Random? random,
    int Function()? elapsedMilliseconds,
  }) : _random = random ?? Random(),
       _elapsed = elapsedMilliseconds {
    _clock.start();
  }

  final MinigameRepository repository;
  final int questId;
  final int? minigameId;
  final Random _random;
  final int Function()? _elapsed;
  final _clock = Stopwatch();
  Timer? _timer;
  bool _disposed = false;
  int _deadline = 0;
  int _targetDeadline = 0;
  int? _attemptId;
  int? _finishedScore;
  MinigameAttempt? result;
  MinigameReward? reward;
  bool checkingReward = false;
  WastePhase phase = WastePhase.loading;
  WasteAction action = WasteAction.start;
  Object? error;
  WasteTarget target = const WasteTarget(0, 0, 0);
  int seconds = 20;
  int score = 0;
  int minScore = 0;
  int get _now => _elapsed?.call() ?? _clock.elapsedMilliseconds;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _run(
    WasteAction nextAction,
    Future<void> Function() operation,
  ) async {
    if (_disposed) return;
    action = nextAction;
    phase = WastePhase.loading;
    error = null;
    _notify();
    try {
      await operation();
    } catch (failure) {
      if (_disposed) return;
      error = failure;
      phase = WastePhase.error;
    }
    _notify();
  }

  Future<void> start() => _run(WasteAction.start, () async {
    if (minigameId == null) {
      phase = WastePhase.unsupported;
      return;
    }
    final game = await repository.getMinigame(minigameId!);
    if (_disposed) return;
    if (!game.isCollectWaste) {
      phase = WastePhase.unsupported;
      return;
    }
    final attempt = await repository.start(questId, minigameId!);
    if (_disposed) return;
    _attemptId = attempt.id;
    minScore = game.minScore!;
    score = 0;
    seconds = 20;
    result = null;
    reward = null;
    _finishedScore = null;
    target = WasteTarget(0, _random.nextInt(9), _random.nextInt(3));
    _deadline = _now + 20000;
    _targetDeadline = _now + 1400;
    phase = WastePhase.playing;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => tick());
  });

  void _nextTarget(int now) {
    target = WasteTarget(
      target.sequence + 1,
      (target.cell + 1 + _random.nextInt(8)) % 9,
      _random.nextInt(3),
    );
    _targetDeadline = now + 1400;
  }

  void collect(WasteTarget tapped) {
    final now = _now;
    if (phase != WastePhase.playing ||
        tapped != target ||
        now >= _deadline ||
        now >= _targetDeadline) {
      return;
    }
    score++;
    _nextTarget(now);
    _notify();
  }

  void tick() {
    if (phase != WastePhase.playing || _disposed) return;
    final now = _now;
    if (now >= _deadline) {
      _timer?.cancel();
      seconds = 0;
      _finishedScore = score;
      unawaited(_finish());
      return;
    }
    seconds = ((_deadline - now + 999) ~/ 1000);
    if (now >= _targetDeadline) _nextTarget(now);
    _notify();
  }

  Future<void> _finish() => _run(WasteAction.finish, () async {
    final completed = await repository.finish(
      _attemptId!,
      minigameId!,
      _finishedScore!,
    );
    if (_disposed) return;
    if (completed.status != 'COMPLETED' ||
        completed.score == null ||
        completed.successful == null) {
      throw const FormatException('Incomplete minigame result');
    }
    result = completed;
    phase = WastePhase.result;
    if (completed.successful == true) unawaited(checkReward());
  });

  Future<void> checkReward() async {
    if (_disposed ||
        checkingReward ||
        result?.successful != true ||
        reward != null) {
      return;
    }
    final completed = result!;
    checkingReward = true;
    _notify();
    try {
      final confirmed = await repository.rewardFor(completed);
      if (!_disposed && result == completed) reward = confirmed;
    } catch (_) {
      // The recorded result remains valid while its reward is unavailable.
    } finally {
      checkingReward = false;
      _notify();
    }
  }

  Future<void> retry() async {
    if (phase != WastePhase.error) return;
    switch (action) {
      case WasteAction.start:
        await start();
      case WasteAction.finish:
        await _finish();
      case WasteAction.cancel:
        await _cancel();
    }
  }

  Future<void> replay() async {
    if (phase != WastePhase.result || checkingReward) return;
    await start();
  }

  Future<void> _cancel() => _run(WasteAction.cancel, () async {
    await repository.cancel(_attemptId!, minigameId!);
    phase = WastePhase.closed;
  });

  Future<void> back() async {
    if (phase == WastePhase.loading) return;
    _timer?.cancel();
    if (_finishedScore != null && result == null) {
      // Keep the score until the server confirms it, including on back/retry.
      await _finish();
      if (phase != WastePhase.result) return;
    } else if (_attemptId != null && result == null) {
      await _cancel();
      return;
    }
    phase = WastePhase.closed;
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
