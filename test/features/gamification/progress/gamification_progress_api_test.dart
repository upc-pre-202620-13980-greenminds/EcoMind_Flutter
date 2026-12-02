import 'dart:async';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/gamification/progress/domain/gamification_progress_repository.dart';
import 'package:ecomind_parents/features/gamification/progress/infrastructure/gamification_progress_repository_impl.dart';
import 'package:ecomind_parents/features/gamification/progress/infrastructure/remote/gamification_progress_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'progress_test_fakes.dart';

void main() {
  const emptyBody = '''
    {"userId":42,"totalEcopoints":0,"currentStreak":0,"longestStreak":0,
    "lastActivityDate":null,"lastProtectedDate":null}
  ''';

  GamificationProgressRepositoryImpl repositoryWith(
    String body, {
    int status = 200,
  }) => GamificationProgressRepositoryImpl(
    api: GamificationProgressApi(
      client: MockClient((_) async => http.Response(body, status)),
    ),
  );

  test(
    'sends a Bearer GET for the active account and maps all fields',
    () async {
      final api = GamificationProgressApi(
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(
            request.url,
            ApiConfig.uri('/api/v1/gamification/me/progress'),
          );
          expect(request.url.queryParameters, isEmpty);
          expect(request.body, isEmpty);
          expect(request.headers['Authorization'], 'Bearer test-token');
          return http.Response('''
          {"userId":42,"totalEcopoints":9223372036854775807,
          "currentStreak":1,"longestStreak":7,"lastActivityDate":"2026-11-23",
          "lastProtectedDate":"2026-11-21",
          "nextWeeklyBonus":{"requiredStreakDays":7,"activityDaysRemaining":6,"ecopoints":7}}
        ''', 200);
        }),
      );
      expect(api.timeout, ApiConfig.timeout);

      final progress = await GamificationProgressRepositoryImpl(api: api)
          .getMyProgress(testSession());
      expect(progress.userId, 42);
      expect(progress.totalEcopoints, 9223372036854775807);
      expect(progress.currentStreak, 1);
      expect(progress.longestStreak, 7);
      expect(progress.lastActivityDate, DateTime.utc(2026, 11, 23));
      expect(progress.lastProtectedDate, DateTime.utc(2026, 11, 21));
      expect(progress.nextWeeklyBonus?.requiredStreakDays, 7);
      expect(progress.nextWeeklyBonus?.activityDaysRemaining, 6);
      expect(progress.nextWeeklyBonus?.ecopoints, 7);
    },
  );

  test('retains explicit zeros and nullable dates for a new account', () async {
    final progress = await repositoryWith(emptyBody)
        .getMyProgress(testSession());
    expect(progress.hasNoActivity, isTrue);
    expect(progress.totalEcopoints, 0);
    expect(progress.currentStreak, 0);
    expect(progress.longestStreak, 0);
    expect(progress.lastActivityDate, isNull);
    expect(progress.lastProtectedDate, isNull);
    expect(progress.nextWeeklyBonus, isNull);
    expect(progress.weeklyBonusPending, isFalse);
    expect(testProgress(points: 0).hasNoActivity, isFalse);
  });

  test(
    'rejects an impossible date, a missing count, and an unexpected owner',
    () async {
      for (final body in [
        emptyBody.replaceFirst(
          '"lastActivityDate":null',
          '"lastActivityDate":"2026-02-30"',
        ),
        emptyBody.replaceFirst(
          '"lastProtectedDate":null',
          '"lastProtectedDate":"2026-11-21T23:00:00Z"',
        ),
        emptyBody.replaceFirst('"totalEcopoints":0,', ''),
        emptyBody.replaceFirst('"userId":42', '"userId":77'),
      ]) {
        await expectLater(
          repositoryWith(body).getMyProgress(testSession()),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'maps 401 to expiry and preserves 403, 404 and other API errors',
    () async {
      for (final body in ['', '{"code":401}']) {
        await expectLater(
          repositoryWith(body, status: 401).getMyProgress(testSession()),
          throwsA(isA<GamificationProgressSessionExpired>()),
        );
      }
      for (final status in [403, 404, 503]) {
        await expectLater(
          repositoryWith(
            '{"code":"TEST","message":"test"}',
            status: status,
          ).getMyProgress(testSession()),
          throwsA(
            isA<ApiException>()
                .having((error) => error.statusCode, 'statusCode', status)
                .having((error) => error.code, 'code', 'TEST'),
          ),
        );
      }
    },
  );

  test(
    'distinguishes a pending bonus from malformed optional bonus data',
    () async {
      final pending = await repositoryWith(
        emptyBody.replaceFirst(
          '"longestStreak":0',
          '"longestStreak":0,"nextWeeklyBonus":null',
        ),
      ).getMyProgress(testSession());
      expect(pending.weeklyBonusPending, isTrue);
      expect(pending.nextWeeklyBonus, isNull);

      final malformed = await repositoryWith(
        emptyBody.replaceFirst(
          '"longestStreak":0',
          '"longestStreak":0,"nextWeeklyBonus":{"requiredStreakDays":8,"activityDaysRemaining":7,"ecopoints":7}',
        ),
      ).getMyProgress(testSession());
      expect(malformed.totalEcopoints, 0);
      expect(malformed.weeklyBonusPending, isFalse);
      expect(malformed.nextWeeklyBonus, isNull);
    },
  );

  test('times out if the client never returns a response', () async {
    final api = GamificationProgressApi(
      client: MockClient((_) => Completer<http.Response>().future),
      timeout: Duration.zero,
    );
    await expectLater(
      api.getMyProgress('test-token'),
      throwsA(isA<TimeoutException>()),
    );
  });
}
