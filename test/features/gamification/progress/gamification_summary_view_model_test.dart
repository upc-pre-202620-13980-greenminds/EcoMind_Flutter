import 'package:ecomind_parents/features/gamification/progress/application/get_gamification_progress_use_case.dart';
import 'package:ecomind_parents/features/gamification/progress/domain/gamification_progress_repository.dart';
import 'package:ecomind_parents/features/gamification/progress/presentation/gamification_summary_state.dart';
import 'package:ecomind_parents/features/gamification/progress/presentation/gamification_summary_view_model.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:flutter_test/flutter_test.dart';

import 'progress_test_fakes.dart';

void main() {
  late TestSessions sessions;
  late TestProgressRepository repository;
  late GamificationSummaryViewModel viewModel;

  setUp(() {
    sessions = TestSessions(testSession());
    repository = TestProgressRepository();
    viewModel = GamificationSummaryViewModel(
      sessionRepository: sessions,
      getProgress: GetGamificationProgressUseCase(repository: repository),
    );
    addTearDown(viewModel.dispose);
  });

  Future<void> receiveRequests() => Future<void>.delayed(Duration.zero);

  test(
    'deduplicates overlapping loads and retries an initial failure',
    () async {
      final first = viewModel.load();
      final duplicate = viewModel.load();
      await receiveRequests();
      expect(repository.requests, hasLength(1));
      expect(viewModel.state.status, GamificationSummaryStatus.loading);

      repository.responses.single.completeError(StateError('network error'));
      await Future.wait([first, duplicate]);
      expect(viewModel.state.status, GamificationSummaryStatus.failed);
      expect(viewModel.state.progress, isNull);

      final retry = viewModel.load();
      await receiveRequests();
      repository.responses.last.complete(testProgress());
      await retry;
      expect(viewModel.state.status, GamificationSummaryStatus.ready);
      expect(viewModel.state.progress?.totalEcopoints, 16);
    },
  );

  test('retains the same session’s last values when a refresh fails', () async {
    final first = viewModel.load();
    await receiveRequests();
    repository.responses.single.complete(testProgress());
    await first;

    final refresh = viewModel.load();
    await receiveRequests();
    expect(viewModel.state.status, GamificationSummaryStatus.loading);
    expect(viewModel.state.progress?.totalEcopoints, 16);
    repository.responses.last.completeError(StateError('network error'));
    await refresh;
    expect(viewModel.state.status, GamificationSummaryStatus.failed);
    expect(viewModel.state.progress?.totalEcopoints, 16);
  });

  test(
    'clears cached progress when switching accounts during a refresh',
    () async {
      final first = viewModel.load();
      await receiveRequests();
      repository.responses[0].complete(testProgress());
      await first;

      final priorRefresh = viewModel.load();
      await receiveRequests();
      sessions.session = testSession(accountId: 77, token: 'second-token');
      final newLoad = viewModel.load();
      await receiveRequests();
      expect(viewModel.state.progress, isNull);

      repository.responses[2].complete(testProgress(accountId: 77, points: 30));
      await newLoad;
      repository.responses[1].complete(testProgress(points: 999));
      await priorRefresh;
      expect(viewModel.state.progress?.userId, 77);
      expect(viewModel.state.progress?.totalEcopoints, 30);
    },
  );

  test(
    'stale 401 cannot expire a new credential for the same account',
    () async {
      final first = viewModel.load();
      await receiveRequests();
      sessions.session = testSession(token: 'rotated-token');

      repository.responses[0].completeError(
        const GamificationProgressSessionExpired(),
      );
      await receiveRequests();
      expect(sessions.clearCount, 0);
      expect(repository.requests.map((session) => session.accessToken), [
        'test-token',
        'rotated-token',
      ]);
      repository.responses[1].complete(testProgress());
      await first;
      expect(viewModel.state.status, GamificationSummaryStatus.ready);
    },
  );

  test(
    'a 401 for the current session removes its data and credential',
    () async {
      final first = viewModel.load();
      await receiveRequests();
      repository.responses[0].complete(testProgress());
      await first;
      final refresh = viewModel.load();
      await receiveRequests();
      repository.responses[1].completeError(
        const GamificationProgressSessionExpired(),
      );
      await refresh;
      expect(sessions.clearCount, 1);
      expect(viewModel.state.status, GamificationSummaryStatus.sessionExpired);
      expect(viewModel.state.progress, isNull);
    },
  );

  test('missing and expired sessions make no HTTP request', () async {
    sessions.session = null;
    await viewModel.load();
    expect(viewModel.state.status, GamificationSummaryStatus.sessionExpired);
    expect(sessions.clearCount, 0);

    sessions.session = Session(
      accessToken: 'expired-token',
      expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
      accountId: 42,
    );
    await viewModel.load();
    expect(viewModel.state.status, GamificationSummaryStatus.sessionExpired);
    expect(sessions.clearCount, 1);
    expect(repository.requests, isEmpty);
  });
}
