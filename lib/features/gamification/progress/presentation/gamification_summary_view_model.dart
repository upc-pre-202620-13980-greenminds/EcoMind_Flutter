import 'dart:async';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:flutter/foundation.dart';

import '../application/get_gamification_progress_use_case.dart';
import '../domain/gamification_progress.dart';
import '../domain/gamification_progress_repository.dart';
import 'gamification_summary_state.dart';

class GamificationSummaryViewModel extends ChangeNotifier {
  GamificationSummaryViewModel({
    required SessionRepository sessionRepository,
    required this.getProgress,
  }) : _sessions = sessionRepository;

  final SessionRepository _sessions;
  final GetGamificationProgressUseCase getProgress;

  GamificationSummaryState _state = const GamificationSummaryState();
  GamificationSummaryState get state => _state;

  Session? _stateSession;
  _ProgressRequest? _request;
  bool _disposed = false;

  Future<void> load() async {
    final Session? session;
    try {
      session = await _sessions.getSession();
    } catch (_) {
      if (!_disposed) {
        _request = null;
        _stateSession = null;
        _update(GamificationSummaryStatus.failed);
      }
      return;
    }
    if (_disposed) return;

    final isActive = _isActive(session);
    final pending = _request;
    if (pending != null &&
        pending.wasActive == isActive &&
        _sameSession(pending.session, session)) {
      return pending.done.future;
    }

    final request = _ProgressRequest(session, wasActive: isActive);
    _request = request;
    final previous = _sameSession(_stateSession, session) && isActive
        ? _state.progress
        : null;
    _stateSession = session;
    _update(GamificationSummaryStatus.loading, previous);
    unawaited(_read(request, previous));
    return request.done.future;
  }

  Future<void> _read(
    _ProgressRequest request,
    GamificationProgress? previous,
  ) async {
    final session = request.session;
    var status = GamificationSummaryStatus.sessionExpired;
    GamificationProgress? progress;
    try {
      if (!_owns(request)) return;
      if (session != null && _isActive(session)) {
        try {
          progress = await getProgress.execute(session);
          status = GamificationSummaryStatus.ready;
        } on GamificationProgressSessionExpired {
          // The server no longer accepts the captured credential.
        } catch (_) {
          status = GamificationSummaryStatus.failed;
          progress = previous;
        }
      }

      if (!_owns(request)) return;
      final actual = await _sessions.getSession();
      if (!_owns(request)) return;

      if (!_sameSession(session, actual)) {
        _request = null;
        _stateSession = null;
        _update(GamificationSummaryStatus.loading);
        await load();
        return;
      }

      if (status == GamificationSummaryStatus.sessionExpired ||
          !_isActive(actual)) {
        _stateSession = null;
        final clearing = actual == null ? null : _sessions.clearSession();
        _update(GamificationSummaryStatus.loading);
        if (clearing != null) await clearing;
        if (_owns(request)) _update(GamificationSummaryStatus.sessionExpired);
        return;
      }
      _update(status, progress);
    } catch (_) {
      if (_owns(request)) _update(GamificationSummaryStatus.failed);
    } finally {
      if (_owns(request)) _request = null;
      request.done.complete();
    }
  }

  bool _owns(_ProgressRequest request) =>
      !_disposed && identical(_request, request);

  bool _isActive(Session? session) =>
      session != null && !session.isExpired(DateTime.now());

  bool _sameSession(Session? first, Session? second) =>
      first?.accountId == second?.accountId &&
      first?.accessToken == second?.accessToken &&
      first?.expiresAt == second?.expiresAt;

  void _update(
    GamificationSummaryStatus status, [
    GamificationProgress? progress,
  ]) {
    _state = GamificationSummaryState(status: status, progress: progress);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _request = null;
    super.dispose();
  }
}

class _ProgressRequest {
  _ProgressRequest(this.session, {required this.wasActive});

  final Session? session;
  final bool wasActive;
  final done = Completer<void>();
}
