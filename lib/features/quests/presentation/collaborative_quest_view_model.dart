import 'package:flutter/foundation.dart';

import '../domain/collaborative_quest.dart';
import '../application/collaborative_quest_use_cases.dart';
import 'quest_operation_state.dart';

class CollaborativeQuestViewModel extends ChangeNotifier {
  CollaborativeQuestViewModel({required this.useCases});
  final CollaborativeQuestUseCases useCases;
  int _pending = 0;
  bool _disposed = false;
  Object? _error;
  QuestOperationState get operationState =>
      QuestOperationState(isBusy: _pending > 0, error: _error);
  Future<T> _perform<T>(Future<T> Function() action) async {
    _pending++;
    _error = null;
    if (!_disposed) notifyListeners();
    try {
      return await action();
    } catch (error) {
      _error = error;
      rethrow;
    } finally {
      _pending--;
      if (!_disposed) notifyListeners();
    }
  }

  Future<List<QuestInvitation>> invitations() =>
      _perform(() => useCases.invitations());
  Future<QuestParty> state(int questId, {int? sessionId}) =>
      _perform(() => useCases.state(questId, sessionId: sessionId));
  Future<void> create(int questId) => _perform(() => useCases.create(questId));
  Future<void> start(int sessionId) =>
      _perform(() => useCases.start(sessionId));
  Future<void> cancel(int sessionId) =>
      _perform(() => useCases.cancel(sessionId));
  Future<void> invite(int sessionId, int userId) =>
      _perform(() => useCases.invite(sessionId, userId));
  Future<void> accept(int memberId) =>
      _perform(() => useCases.accept(memberId));
  Future<void> decline(int memberId) =>
      _perform(() => useCases.decline(memberId));
  Future<void> leave(int memberId) => _perform(() => useCases.leave(memberId));
  Future<void> remove(int memberId) =>
      _perform(() => useCases.remove(memberId));
  Future<Map<int, QuestPerson>> people(Set<int> ids) =>
      _perform(() => useCases.people(ids));
  Future<List<QuestPerson>> friends() => _perform(() => useCases.friends());
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
