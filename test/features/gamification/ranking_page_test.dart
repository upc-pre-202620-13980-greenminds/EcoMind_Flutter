import 'dart:async';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/gamification/domain/ranking.dart';
import 'package:ecomind_parents/features/gamification/infrastructure/ranking_repository.dart';
import 'package:ecomind_parents/features/gamification/presentation/ranking_page.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quest_api.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/family_api.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('only the latest selected scope can update the ranking', (
    tester,
  ) async {
    final repository = _Rankings();
    await tester.pumpWidget(_app(repository));

    await tester.tap(find.text('Global'));
    await tester.pump();
    await tester.tap(find.text('Friends'));
    await tester.pump();

    repository.requests[2].complete(_ranking('Friend result'));
    await tester.pump();
    expect(find.text('Friend result'), findsOneWidget);

    repository.requests[1].complete(_ranking('Older global result'));
    repository.requests[0].complete(_ranking('Older local result'));
    await tester.pump();

    expect(find.text('Friend result'), findsOneWidget);
    expect(find.text('Older global result'), findsNothing);
    expect(find.text('Older local result'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('missing locality opens Communities in Spanish', (tester) async {
    final repository = _Rankings();
    var openedCommunities = false;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      _app(
        repository,
        locale: const Locale('es', '419'),
        onChooseLocality: () => openedCommunities = true,
      ),
    );
    repository.requests.single.complete(const Ranking.noLocality());
    await tester.pumpAndSettle();
    expect(
      find.text('Elige tu localidad para ver el ranking local'),
      findsOneWidget,
    );
    expect(find.text('No hay información disponible'), findsNothing);
    await tester.tap(find.text('Ir a Comunidades'));
    expect(openedCommunities, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an expired ranking session offers sign-in', (tester) async {
    final repository = _Rankings();
    var openedSignIn = false;
    await tester.pumpWidget(
      _app(repository, onSignIn: () => openedSignIn = true),
    );
    repository.requests.single.completeError(
      const ApiException(statusCode: 401, code: 'UNAUTHORIZED', message: ''),
    );
    await tester.pump();
    await tester.tap(find.text('Sign in'));
    expect(openedSignIn, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Widget _app(
  _Rankings repository, {
  VoidCallback? onSignIn,
  VoidCallback? onChooseLocality,
  Locale locale = const Locale('en'),
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: RankingPage(
      repository: repository,
      isActive: true,
      onSignIn: onSignIn ?? () {},
      onChooseLocality: onChooseLocality,
    ),
  ),
);

Ranking _ranking(String name) => Ranking(
  entries: [
    RankingEntry(position: 1, name: name, ecopoints: 9, isCurrent: false),
  ],
  currentEntry: null,
);

class _Rankings implements RankingRepository {
  final requests = <Completer<Ranking>>[];

  @override
  Future<Ranking> load(RankingType type, RankingPeriod period) {
    final request = Completer<Ranking>();
    requests.add(request);
    return request.future;
  }

  @override
  FamilyApi get families => throw UnimplementedError();

  @override
  QuestApi get quests => throw UnimplementedError();

  @override
  SessionRepository get sessions => throw UnimplementedError();
}
