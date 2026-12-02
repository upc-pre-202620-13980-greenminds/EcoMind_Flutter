import 'package:flutter/foundation.dart';

import '../application/register_for_event_use_case.dart';
import '../application/leave_event_use_case.dart';
import '../application/cancel_event_group_use_case.dart';
import '../application/delete_community_event_use_case.dart';
import '../domain/event_participation.dart';

class EventActionsViewModel extends ChangeNotifier {
  EventActionsViewModel({
    required this.register,
    required this.leaveEvent,
    required this.cancelGroup,
    required this.deleteEvent,
  });
  final RegisterForEventUseCase register;
  final LeaveEventUseCase leaveEvent;
  final CancelEventGroupUseCase cancelGroup;
  final DeleteCommunityEventUseCase deleteEvent;
  bool busy = false;
  Object? error;
  bool _disposed = false;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> _run(Future<void> Function() operation) async {
    if (busy || _disposed) return false;
    busy = true;
    error = null;
    _notify();
    try {
      await operation();
      return !_disposed;
    } catch (failure) {
      error = failure;
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<bool> join(EventParticipation item, {required bool asFamily}) async {
    if (!item.active || item.joined || (asFamily && item.familyId == null)) {
      return false;
    }
    return _run(
      () => register.execute(
        item.event.id,
        familyId: asFamily ? item.familyId : null,
      ),
    );
  }

  Future<bool> leave(EventParticipation item, {bool group = false}) async {
    if (group) {
      if (!item.canCancelGroup || item.registrationId == null) return false;
      return _run(
        () => cancelGroup.execute(item.event.id, item.registrationId!),
      );
    }
    if (item.creator) return _run(() => deleteEvent.execute(item.event.id));
    if (!item.joined) return false;
    return _run(() => leaveEvent.execute(item.event.id));
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
