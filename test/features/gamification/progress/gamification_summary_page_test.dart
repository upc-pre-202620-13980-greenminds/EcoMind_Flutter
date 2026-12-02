import 'package:ecomind_parents/core/theme.dart';
import 'package:ecomind_parents/features/gamification/progress/application/get_gamification_progress_use_case.dart';
import 'package:ecomind_parents/features/gamification/progress/domain/gamification_progress.dart';
import 'package:ecomind_parents/features/gamification/progress/domain/gamification_progress_repository.dart';
import 'package:ecomind_parents/features/gamification/progress/presentation/gamification_summary_page.dart';
import 'package:ecomind_parents/features/gamification/progress/presentation/gamification_summary_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'progress_test_fakes.dart';

void main() {
  late TestProgressRepository repository;
  late GamificationSummaryViewModel viewModel;
  late GlobalKey<NavigatorState> navigator;
  late int expiryCount;

  setUp(() {
    repository = TestProgressRepository();
    navigator = GlobalKey<NavigatorState>();
    expiryCount = 0;
    viewModel = GamificationSummaryViewModel(
      sessionRepository: TestSessions(testSession()),
      getProgress: GetGamificationProgressUseCase(repository: repository),
    );
    addTearDown(viewModel.dispose);
  });

  Future<void> openPage(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double textScale = 1,
    double width = 360,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        locale: locale,
        theme: const MaterialTheme(ecoMindTextTheme).light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child!,
        ),
        home: GamificationSummaryPage(
          viewModel: viewModel,
          onSessionExpired: () => expiryCount++,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders accessible loading and the returned values and dates', (
    tester,
  ) async {
    await openPage(tester);
    final semantics = tester.ensureSemantics();
    try {
      await tester.pump();
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    } finally {
      semantics.dispose();
    }

    repository.responses.single.complete(testProgress());
    await tester.pumpAndSettle();
    expect(find.text('Gamification progress'), findsOneWidget);
    expect(find.text('EcoPoints'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);
    expect(find.text('Nov 23, 2026'), findsOneWidget);
    expect(find.text('Nov 21, 2026'), findsOneWidget);
    expect(find.text('42'), findsNothing);
  });

  testWidgets(
    'shows explicit zeros and no dates in the localized empty state',
    (tester) async {
      await openPage(
        tester,
        locale: const Locale('es', '419'),
        textScale: 2,
        width: 320,
      );
      repository.responses.single.complete(
        const GamificationProgress(
          userId: 42,
          totalEcopoints: 0,
          currentStreak: 0,
          longestStreak: 0,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Progreso de gamificación'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('0 días'), findsNWidgets(2));
      expect(find.text('Última actividad'), findsNothing);
      expect(find.text('Último día protegido'), findsNothing);
      final emptyMessage = find.text('Aún no tienes actividad registrada.');
      await tester.scrollUntilVisible(emptyMessage, 120);
      expect(emptyMessage, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows the next bonus on a narrow localized screen', (
    tester,
  ) async {
    await openPage(
      tester,
      locale: const Locale('es', '419'),
      textScale: 2,
      width: 320,
    );
    repository.responses.single.complete(
      const GamificationProgress(
        userId: 42,
        totalEcopoints: 36,
        currentStreak: 6,
        longestStreak: 6,
        nextWeeklyBonus: WeeklyStreakBonus(
          requiredStreakDays: 7,
          activityDaysRemaining: 1,
          ecopoints: 7,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bonus = find.text('Próxima bonificación por racha');
    await tester.scrollUntilVisible(bonus, 100);
    expect(bonus, findsOneWidget);
    expect(find.text('+7 EcoPoints'), findsOneWidget);
    expect(
      find.text('Alcanza una racha de 7 días. Falta 1 día activo.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('offers retry and reloads when the route becomes visible again', (
    tester,
  ) async {
    await openPage(tester);
    repository.responses[0].completeError(StateError('network error'));
    await tester.pumpAndSettle();
    expect(find.text('We couldn’t load your progress.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    repository.responses[1].complete(testProgress());
    await tester.pumpAndSettle();
    expect(find.text('16'), findsOneWidget);

    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Other page')),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.requests, hasLength(2));
    navigator.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(repository.requests, hasLength(3));
    expect(find.text('16'), findsOneWidget);

    repository.responses[2].completeError(StateError('refresh failed'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'We couldn’t refresh your progress. Showing the last available values.',
      ),
      findsOneWidget,
    );
    expect(find.text('16'), findsOneWidget);
  });

  testWidgets('signals session expiry to the route caller', (tester) async {
    await openPage(tester);
    repository.responses.single.completeError(
      const GamificationProgressSessionExpired(),
    );
    await tester.pumpAndSettle();
    expect(expiryCount, 1);
    expect(
      find.text('Your session has expired. Sign in again.'),
      findsOneWidget,
    );
  });
}
