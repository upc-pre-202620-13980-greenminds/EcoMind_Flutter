import 'dart:async';

import 'package:ecomind_parents/features/gamification/progress/domain/gamification_progress.dart';
import 'package:ecomind_parents/features/gamification/progress/domain/gamification_progress_repository.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

class TestSessions implements SessionRepository {
  TestSessions(this.session);

  Session? session;
  int clearCount = 0;

  @override
  Future<void> clearSession() async {
    clearCount++;
    session = null;
  }

  @override
  Future<Session?> getSession() async => session;

  @override
  Future<void> saveSession(Session session) async => this.session = session;
}

class TestProgressRepository implements GamificationProgressRepository {
  final requests = <Session>[];
  final responses = <Completer<GamificationProgress>>[];

  @override
  Future<GamificationProgress> getMyProgress(Session session) {
    requests.add(session);
    final response = Completer<GamificationProgress>();
    responses.add(response);
    return response.future;
  }
}

Session testSession({int accountId = 42, String token = 'test-token'}) =>
    Session(
      accessToken: token,
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
      accountId: accountId,
    );

GamificationProgress testProgress({int accountId = 42, int points = 16}) =>
    GamificationProgress(
      userId: accountId,
      totalEcopoints: points,
      currentStreak: 1,
      longestStreak: 7,
      lastActivityDate: DateTime.utc(2026, 11, 23),
      lastProtectedDate: DateTime.utc(2026, 11, 21),
    );
