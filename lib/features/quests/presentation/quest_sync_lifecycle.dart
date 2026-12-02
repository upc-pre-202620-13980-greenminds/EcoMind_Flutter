import 'package:flutter/widgets.dart';

import '../application/quest_sync_coordinator.dart';

/// Translates Flutter lifecycle events into application coordinator commands.
class QuestSyncLifecycle extends StatefulWidget {
  const QuestSyncLifecycle({
    super.key,
    required this.coordinator,
    required this.child,
  });

  final QuestSyncCoordinator coordinator;
  final Widget child;

  @override
  State<QuestSyncLifecycle> createState() => _QuestSyncLifecycleState();
}

class _QuestSyncLifecycleState extends State<QuestSyncLifecycle>
    with WidgetsBindingObserver {
  void _updateLifecycle() {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) {
      widget.coordinator.start();
    } else {
      widget.coordinator.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateLifecycle();
  }

  @override
  void didUpdateWidget(QuestSyncLifecycle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coordinator != widget.coordinator) {
      oldWidget.coordinator.stop();
      _updateLifecycle();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _updateLifecycle();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.coordinator.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
