import 'dart:async';

import 'package:ecomind_parents/core/theme.dart';
import 'package:ecomind_parents/features/gamification/rewards/domain/reward_date_range.dart';
import 'package:ecomind_parents/features/gamification/rewards/domain/reward_history.dart';
import 'package:ecomind_parents/features/gamification/rewards/domain/reward_history_repository.dart';
import 'package:ecomind_parents/features/gamification/rewards/presentation/reward_history_page.dart';
import 'package:ecomind_parents/features/gamification/rewards/presentation/reward_history_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'an initial retry refreshes the cutoff and a page retry keeps it',
    () async {
      final repository = _FakeRepository();
      var now = DateTime(2026, 12, 2, 10);
      final model = RewardHistoryViewModel(
        repository: repository,
        clock: () => now,
      );
      addTearDown(model.dispose);
      const offline = RewardHistoryException(RewardHistoryFailure.connection);

      final initial = model.load();
      repository.calls.last.completeError(offline);
      await initial;

      now = now.add(const Duration(minutes: 1));
      final retryInitial = model.retry();
      final cutoff = now.toUtc();
      expect(repository.calls.last.asOf, cutoff);
      repository.calls.last.complete(
        _page(0, [_reward('QUEST')], hasNext: true),
      );
      await retryInitial;

      final secondPage = model.loadMore();
      repository.calls.last.completeError(offline);
      await secondPage;

      now = now.add(const Duration(minutes: 1));
      final retryPage = model.retry();
      expect(repository.calls.last.page, 1);
      expect(repository.calls.last.asOf, cutoff);
      repository.calls.last.complete(_page(1, []));
      await retryPage;
    },
  );

  test(
    'pagination keeps its cutoff and deduplicates overlapping rows',
    () async {
      final repository = _FakeRepository();
      var now = DateTime(2026, 12, 2, 10);
      final model = RewardHistoryViewModel(
        repository: repository,
        clock: () => now,
      );
      addTearDown(model.dispose);

      final first = model.load();
      final cutoff = now.toUtc();
      expect(repository.calls.single.asOf, cutoff);
      final repeated = _reward('QUEST');
      repository.calls.single.complete(_page(0, [repeated], hasNext: true));
      await first;

      now = now.add(const Duration(minutes: 2));
      final second = model.loadMore();
      expect(repository.calls.last.asOf, cutoff);
      final bonus = _reward('STREAK_BONUS');
      repository.calls.last.complete(_page(1, [repeated, bonus, bonus]));
      await second;
      expect(model.items.map((item) => item.id), [repeated.id, bonus.id]);

      final reload = model.load();
      expect(repository.calls.last.asOf, now.toUtc());
      repository.calls.last.complete(_page(0, []));
      await reload;
    },
  );

  testWidgets('keeps rows when loading and retrying the next page', (
    tester,
  ) async {
    final repository = _FakeRepository();
    await _mount(tester, repository);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repository.calls.single.complete(
      _page(0, [_reward('QUEST')], hasNext: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quest completed'), findsOneWidget);
    expect(find.text('+10 EcoPoints'), findsOneWidget);
    expect(find.text('+2 gems'), findsOneWidget);
    expect(find.text('+1 EcoPoints'), findsNothing);

    await tester.tap(find.text('Load more'));
    await tester.pump();
    expect(find.text('Quest completed'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repository.calls.last.completeError(
      const RewardHistoryException(RewardHistoryFailure.connection),
    );
    await tester.pumpAndSettle();
    expect(find.text('Quest completed'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(repository.calls.last.range, repository.calls.first.range);
    expect(repository.calls.map((call) => call.page), [0, 1, 1]);
    repository.calls.last.complete(_page(1, [_reward('FUTURE_TYPE')]));
    await tester.pumpAndSettle();

    expect(find.text('Quest completed'), findsOneWidget);
    expect(find.text('Reward earned'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Quest completed')).dy,
      lessThan(tester.getTopLeft(find.text('Reward earned')).dy),
    );
  });

  testWidgets('cancels, rejects inverted dates, applies a day and resets', (
    tester,
  ) async {
    final repository = _FakeRepository();
    await _mount(tester, repository);
    repository.calls.single.complete(_page(0, []));
    await tester.pumpAndSettle();
    expect(find.text('No rewards yet'), findsOneWidget);
    expect(find.text('Feb 1, 2024'), findsOneWidget);
    expect(find.text('Mar 1, 2024'), findsOneWidget);

    await tester.tap(find.text('Change date range'));
    await tester.pumpAndSettle();
    final material = MaterialLocalizations.of(
      tester.element(find.byType(DateRangePickerDialog)),
    );
    await tester.tap(find.byTooltip(material.closeButtonTooltip));
    await tester.pumpAndSettle();
    expect(repository.calls, hasLength(1));

    await tester.tap(find.text('Change date range'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(material.inputDateModeButtonLabel));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '2/20/2024');
    await tester.enterText(fields.at(1), '2/19/2024');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text(material.invalidDateRangeLabel), findsOneWidget);
    expect(repository.calls, hasLength(1));

    await tester.enterText(fields.at(1), '2/20/2024');
    await tester.tap(find.text('Apply'));
    await tester.pump();
    expect(repository.calls.last.page, 0);
    expect(
      repository.calls.last.range,
      RewardDateRange(DateTime(2024, 2, 20), DateTime(2024, 2, 20)),
    );
    repository.calls.last.complete(_page(0, []));
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);
    expect(find.text('Feb 20, 2024'), findsNWidgets(2));

    await tester.tap(find.text('Reset dates'));
    repository.calls.last.complete(_page(0, []));
    await tester.pumpAndSettle();
    expect(repository.calls.last.range, repository.calls.first.range);
    expect(find.text('No rewards yet'), findsOneWidget);
  });

  testWidgets(
    'renders the granted reward and range in Latin American Spanish',
    (tester) async {
      final repository = _FakeRepository();
      await _mount(tester, repository, locale: const Locale('es', '419'));
      repository.calls.single.complete(_page(0, [_reward('STREAK_BONUS')]));
      await tester.pumpAndSettle();

      expect(find.text('Historial de recompensas'), findsOneWidget);
      expect(find.text('Cambiar rango de fechas'), findsOneWidget);
      expect(find.text('Bonificación semanal por racha'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows the session action and delegates sign-in to the host', (
    tester,
  ) async {
    final repository = _FakeRepository();
    var sessionActionCount = 0;
    await _mount(
      tester,
      repository,
      onSessionExpired: () => sessionActionCount++,
    );
    repository.calls.single.completeError(
      const RewardHistoryException(RewardHistoryFailure.sessionExpired),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Your session has expired. Sign in again.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Sign in'));
    expect(sessionActionCount, 1);
  });

  test(
    'a new range discards previous page results and resets paging',
    () async {
      final repository = _FakeRepository();
      final model = RewardHistoryViewModel(repository: repository);
      addTearDown(model.dispose);
      final load = model.load();
      repository.calls.last.complete(
        _page(0, [_reward('QUEST')], hasNext: true),
      );
      await load;
      final stale = model.loadMore();
      final current = model.applyRange(
        RewardDateRange(DateTime(2024, 2, 18), DateTime(2024, 2, 18)),
      );
      expect(model.items, isEmpty);
      expect(repository.calls.map((call) => call.page), [0, 1, 0]);
      repository.calls.last.complete(_page(0, [_reward('MINIGAME')]));
      await current;
      repository.calls[1].complete(_page(1, [_reward('STREAK_BONUS')]));
      await stale;

      expect(model.items.single.source.type, 'MINIGAME');
      expect(model.hasNext, isFalse);
      expect(model.isLoading, isFalse);
      await model.loadMore();
      expect(repository.calls, hasLength(3));
    },
  );

  test(
    'the completion of a pending request tolerates screen disposal',
    () async {
      final repository = _FakeRepository();
      final model = RewardHistoryViewModel(repository: repository);
      final load = model.load();
      model.dispose();
      repository.calls.single.complete(_page(0, []));
      await load;
    },
  );
}

Future<void> _mount(
  WidgetTester tester,
  _FakeRepository repository, {
  Locale locale = const Locale('en'),
  VoidCallback? onSessionExpired,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 800);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: const MaterialTheme(ecoMindTextTheme).light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RewardHistoryPage(
        viewModel: RewardHistoryViewModel(
          repository: repository,
          clock: () => DateTime(2024, 3, 1),
        ),
        onSessionExpired: onSessionExpired,
      ),
    ),
  );
}

RewardHistoryPageData _page(
  int page,
  List<RewardHistoryEntry> items, {
  bool hasNext = false,
}) =>
    RewardHistoryPageData(items: items, page: page, size: 20, hasNext: hasNext);

RewardHistoryEntry _reward(String type) => RewardHistoryEntry(
  id: type,
  source: (type: type, executionId: 'test-execution'),
  beneficiary: (type: 'USER', id: 42),
  baseReward: (ecopoints: 1, gems: 0),
  grantedReward: (ecopoints: 10, gems: 2),
  occurredAt: DateTime(2024, 2, 28, 13).toUtc(),
);

class _FakeRepository implements RewardHistoryRepository {
  final calls = <_PageCall>[];

  @override
  Future<RewardHistoryPageData> getPage(
    RewardDateRange range,
    int page, {
    DateTime? asOf,
  }) {
    final call = _PageCall(range, page, asOf);
    calls.add(call);
    return call.future;
  }
}

class _PageCall {
  _PageCall(this.range, this.page, this.asOf);

  final RewardDateRange range;
  final int page;
  final DateTime? asOf;
  final _result = Completer<RewardHistoryPageData>();

  Future<RewardHistoryPageData> get future => _result.future;

  void complete(RewardHistoryPageData result) => _result.complete(result);
  void completeError(Object error) => _result.completeError(error);
}
