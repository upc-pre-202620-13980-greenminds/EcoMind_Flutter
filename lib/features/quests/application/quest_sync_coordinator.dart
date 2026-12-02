import 'dart:async';
import 'dart:developer' as developer;

import 'synchronize_quests_use_case.dart';

/// Owns foreground retries and subscriptions; platform lifecycle stays in UI.
class QuestSyncCoordinator {
  QuestSyncCoordinator({
    required this.synchronizeQuests,
    this.retryInterval = const Duration(seconds: 30),
  });

  final SynchronizeQuestsUseCase synchronizeQuests;
  final Duration retryInterval;
  Timer? _timer;
  StreamSubscription<void>? _changes;
  bool _active = false, _running = false, _disposed = false;

  void start() {
    if (_active || _disposed) return;
    _active = true;
    _changes = synchronizeQuests.changes.listen((_) {
      unawaited(_synchronize());
    });
    _timer = Timer.periodic(retryInterval, (_) {
      unawaited(_synchronize());
    });
    unawaited(_synchronize());
  }

  void stop() {
    _active = false;
    _timer?.cancel();
    _timer = null;
    unawaited(_changes?.cancel());
    _changes = null;
  }

  Future<void> _synchronize() async {
    if (!_active || _running) return;
    _running = true;
    try {
      await synchronizeQuests.execute();
    } catch (error) {
      // The durable outbox will be retried on the next trigger.
      developer.log(
        'Quest synchronization deferred: ${error.runtimeType}',
        name: 'quests',
      );
    } finally {
      _running = false;
    }
  }

  void dispose() {
    _disposed = true;
    stop();
  }
}
