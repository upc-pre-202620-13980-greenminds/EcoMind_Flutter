import 'quest_test_dependencies.dart';

import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_page.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_state.dart';

import 'dart:math';

import 'package:ecomind_parents/features/quests/domain/minigame.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/minigame_repository.dart';
import 'package:ecomind_parents/features/quests/domain/quest_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_page.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('collecting advances the target, ignores stale taps, and enforces deadlines', () async {
    var now = 0;
    final repository = FakeMinigames();
    final game = wasteModel(
      repository: repository,
      questId: 2,
      minigameId: 8,
      random: Random(1),
      elapsedMilliseconds: () => now,
    );
    addTearDown(game.dispose);
    await game.start();
    final first = game.state.target;
    game.collect(first);
    game.collect(first);
    expect(game.state.score, 1);
    expect(game.state.target.cell, isNot(first.cell));
    now = 1400;
    final expired = game.state.target;
    game.collect(expired);
    expect(game.state.score, 1);
    game.tick();
    expect(game.state.target.sequence, 2);
    now = 20000;
    game.collect(game.state.target);
    expect(game.state.score, 1);
    game.tick();
    await Future<void>.delayed(Duration.zero);
    expect(game.state.phase, WastePhase.result);
    expect(repository.scores, [1]);
    expect(game.state.result!.successful, isFalse);
  });

  test(
    'failed result retries the same attempt and frozen score, then replays',
    () async {
      var now = 0;
      final repository = FakeMinigames()..failFinish = true;
      final game = wasteModel(
        repository: repository,
        questId: 2,
        minigameId: 8,
        elapsedMilliseconds: () => now,
      );
      addTearDown(game.dispose);
      await game.start();
      game.collect(game.state.target);
      game.collect(game.state.target);
      now = 20000;
      game.tick();
      await Future<void>.delayed(Duration.zero);
      expect(game.state.phase, WastePhase.error);
      expect(game.state.action, WasteAction.finish);
      repository.failFinish = false;
      await game.retry();
      await Future<void>.delayed(Duration.zero);
      expect(repository.starts, 1);
      expect(repository.scores, [2, 2]);
      expect(game.state.result!.score, 2);
      expect(game.state.reward, (ecopoints: 0, gems: 0));
      await game.replay();
      expect(repository.starts, 2);
      expect(game.state.phase, WastePhase.playing);
      expect(game.state.score, 0);
    },
  );

  test('leaving retries a failed cancellation before closing', () async {
    final repository = FakeMinigames()..failCancel = true;
    final game = wasteModel(repository: repository, questId: 2, minigameId: 8);
    addTearDown(game.dispose);
    await game.start();
    await game.back();
    expect(game.state.phase, WastePhase.error);
    expect(game.state.action, WasteAction.cancel);
    repository.failCancel = false;
    await game.retry();
    expect(game.state.phase, WastePhase.closed);
    expect(repository.cancellations, 2);
    expect(repository.scores, isEmpty);
  });

  test('unknown games never create attempts', () async {
    final repository = FakeMinigames()..url = '/games/other';
    final game = wasteModel(repository: repository, questId: 2, minigameId: 8);
    addTearDown(game.dispose);
    await game.start();
    expect(game.state.phase, WastePhase.unsupported);
    expect(repository.starts, 0);
  });

  testWidgets(
    'completion uses Globilini, keeps replay at the bottom and confirms rewards separately',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var now = 0;
      final repository = PendingRewardMinigames();
      final model = wasteModel(
        repository: repository,
        questId: 2,
        minigameId: 8,
        elapsedMilliseconds: () => now,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: CollectWastePage(viewModel: model),
        ),
      );
      await tester.pumpAndSettle();
      model.collect(model.state.target);
      model.collect(model.state.target);
      now = 20000;
      model.tick();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('¡Reto completado!\n¡Buen trabajo!'), findsOneWidget);
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        'assets/quests/img_quest_completed.png',
      );
      expect(find.byIcon(Icons.emoji_events), findsNothing);
      expect(find.byType(AppBar), findsNothing);
      final replay = find.widgetWithText(PillButton, 'Volver a jugar');
      expect(tester.getBottomRight(replay).dy, closeTo(612, 1));
      expect(tester.widget<PillButton>(replay).buttonHeight, 58);
      expect(find.text('+7 ecopuntos'), findsNothing);
      final checkReward = find.text('Consultar recompensa de nuevo');
      await tester.ensureVisible(checkReward);
      await tester.tap(checkReward);
      await tester.pumpAndSettle();
      expect(find.text('+7 ecopuntos'), findsOneWidget);
      expect(find.text('+2 gemas'), findsOneWidget);
      expect(repository.scores, [2]);
      await tester.tap(replay);
      await tester.pumpAndSettle();
      expect(repository.starts, 2);
      expect(find.byType(GridView), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('mission detail opens the game and back cancels its attempt', (
    tester,
  ) async {
    final repository = FakeQuests();
    final minigames = FakeMinigames();
    registerQuestNavigation(repository, minigames: minigames);
    addTearDown(getIt.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: QuestDetailsPage(
          viewModel: detailsModel(
            repository,
            const Quest(
              id: 2,
              title: 'Recoge residuos',
              description: 'Limpia el parque',
              theme: 'MINIGAME',
              type: 'MINIGAME',
              minigameId: 8,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Iniciar minijuego'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Quedan 20 s'), findsOneWidget);
    expect(minigames.starts, 1);
    final waste = find.byWidgetPredicate(
      (w) => w is InkWell && w.key == const ValueKey('waste-0'),
    );
    await tester.tap(waste);
    await tester.pump();
    expect(find.text('Puntaje de la partida: 1'), findsOneWidget);
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);
    expect(minigames.cancellations, 1);
  });
}

class FakeQuests implements QuestRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeMinigames implements MinigameRepository {
  @override
  Future<List<MinigameAttempt>> attempts(int minigameId) async => [];
  int starts = 0;
  int cancellations = 0;
  bool failFinish = false;
  bool failCancel = false;
  String url = '/games/collect-waste';
  final scores = <int>[];
  @override
  Future<Minigame> getMinigame(int id) async => Minigame(url: url, minScore: 2);
  @override
  Future<MinigameAttempt> start(int questId, int minigameId) async {
    starts++;
    return MinigameAttempt(id: 3, questId: questId, status: 'STARTED');
  }

  @override
  Future<MinigameAttempt> finish(
    int attemptId,
    int minigameId,
    int score,
  ) async {
    scores.add(score);
    if (failFinish) throw Exception('Connection lost');
    return MinigameAttempt(
      id: attemptId,
      questId: 2,
      status: 'COMPLETED',
      score: score,
      successful: score >= 2,
      endDate: DateTime.now(),
    );
  }

  @override
  Future<void> cancel(int attemptId, int minigameId) async {
    cancellations++;
    if (failCancel) throw Exception('Connection lost');
  }

  @override
  Future<MinigameReward?> rewardFor(MinigameAttempt attempt) async =>
      (ecopoints: 0, gems: 0);
}

class PendingRewardMinigames extends FakeMinigames {
  int _lookups = 0;
  @override
  Future<MinigameReward?> rewardFor(MinigameAttempt attempt) async =>
      ++_lookups == 1 ? null : (ecopoints: 7, gems: 2);
}
