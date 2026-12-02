import 'package:flutter/foundation.dart';

import '../application/get_event_participation_use_case.dart';
import '../application/can_create_community_events_use_case.dart';
import '../domain/event_participation.dart';

class CommunityEventsViewModel extends ChangeNotifier {
  CommunityEventsViewModel({
    required this.getParticipation,
    required this.canCreate,
    this.communityId,
    this.mine = false,
  });
  final GetEventParticipationUseCase getParticipation;
  final CanCreateCommunityEventsUseCase canCreate;
  final int? communityId;
  bool mine;
  String query = '';
  bool _disposed = false;
  late Future<List<EventParticipation>> events = _load();
  late final Future<bool> permission = canCreate.execute();
  Future<List<EventParticipation>> _load() =>
      getParticipation.execute(communityId: mine ? null : communityId);
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> refresh() async {
    if (_disposed) return;
    final request = _load();
    events = request;
    _notify();
    try {
      await request;
    } catch (_) {}
  }

  void toggleMine() {
    mine = !mine;
    query = '';
    refresh();
  }

  void showMine() {
    mine = true;
    query = '';
    refresh();
  }

  void search(String value) {
    query = value.trim().toLowerCase();
    _notify();
  }

  List<EventParticipation> filtered(List<EventParticipation> items) => items
      .where((item) => item.event.name.toLowerCase().contains(query))
      .toList();
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
