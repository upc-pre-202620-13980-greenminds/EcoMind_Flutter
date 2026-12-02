import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:flutter/foundation.dart';

import '../../application/group_achievements/group_achievements_use_cases.dart';
import '../../domain/group_achievements/group_achievement.dart';
import '../../domain/users_exception.dart';
import 'group_achievements_state.dart';

class GroupAchievementsViewModel extends ChangeNotifier {
  GroupAchievementsViewModel({required this.useCases, required this.sessions});

  final GroupAchievementsUseCases useCases;
  final SessionRepository sessions;
  GroupAchievementsState _state = const GroupAchievementsState();
  GroupAchievementsState get state => _state;

  Session? _groupsSession;
  int _request = 0;
  bool _disposed = false;

  Future<void> loadGroups() => _load();

  Future<void> selectGroup(AchievementGroupKey key) async {
    final group = _state.groups.where((group) => group.key == key).firstOrNull;
    if (group == null || group.key == _state.selectedGroup?.key) return;
    await _load(group: group);
  }

  Future<void> retry() => _load(group: _state.selectedGroup);

  Future<void> _load({AchievementGroup? group}) async {
    if (_disposed) return;
    final request = ++_request;
    final previous = _state;
    final previousSession = _groupsSession;
    var groups = group == null ? const <AchievementGroup>[] : previous.groups;
    _publish(
      GroupAchievementsState(
        groups: groups,
        selectedGroup: group,
        isLoading: true,
      ),
    );

    try {
      final session = await _readSession();
      if (!_isCurrent(request)) return;
      final sameSession = _matchesSession(previousSession, session);
      if (group != null && !sameSession) {
        throw const UsersException(UsersError.sessionExpired);
      }

      if (group == null) {
        final available = await _readForSession(session, useCases.getMyGroups);
        if (!_isCurrent(request)) return;
        groups = List.unmodifiable(available);
        _groupsSession = session;
        group =
            (sameSession
                ? groups
                      .where((item) => item.key == previous.selectedGroup?.key)
                      .firstOrNull
                : null) ??
            groups
                .where((item) => item.key.type == AchievementGroupType.family)
                .firstOrNull ??
            groups.firstOrNull;
        _publish(
          GroupAchievementsState(
            groups: groups,
            selectedGroup: group,
            isLoading: group != null,
          ),
        );
      }
      final key = group?.key;
      if (key == null || !_isCurrent(request)) return;

      final achievements = await _readForSession(
        session,
        () => useCases.getAchievements(key),
      );
      if (!_isCurrent(request)) return;
      _publish(
        GroupAchievementsState(
          groups: groups,
          selectedGroup: group,
          achievements: List.unmodifiable(achievements),
        ),
      );
    } on UsersException catch (error) {
      if (!_isCurrent(request)) return;
      if (error.error == UsersError.sessionExpired) {
        _groupsSession = null;
        _publish(GroupAchievementsState(error: error.error));
      } else {
        _publish(
          GroupAchievementsState(
            groups: groups,
            selectedGroup: group,
            error: error.error,
          ),
        );
      }
    } catch (_) {
      if (!_isCurrent(request)) return;
      _publish(
        GroupAchievementsState(
          groups: groups,
          selectedGroup: group,
          error: UsersError.unknown,
        ),
      );
    }
  }

  Future<Session> _readSession() async {
    final session = await sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw const UsersException(UsersError.sessionExpired);
    }
    return session;
  }

  Future<T> _readForSession<T>(
    Session session,
    Future<T> Function() read,
  ) async {
    try {
      return await read();
    } finally {
      // A result or error from a previous session must not retain its groups.
      if (!_matchesSession(session, await _readSession())) {
        throw const UsersException(UsersError.sessionExpired);
      }
    }
  }

  bool _matchesSession(Session? previous, Session current) =>
      previous?.accountId == current.accountId &&
      previous?.accessToken == current.accessToken;

  bool _isCurrent(int request) => !_disposed && _request == request;

  void _publish(GroupAchievementsState state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
