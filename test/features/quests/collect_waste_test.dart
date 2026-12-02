import 'dart:math';

import 'package:ecomind_parents/features/quests/domain/minigame.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/infrastructure/minigame_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_controller.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_page.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'minigame_repository_test.dart' show TestSessions;

void main() {
  test('collecting advances the target, ignores stale taps, and enforces deadlines', () async {
    var now = 0;
    final repository = FakeMinigames();
    final game = CollectWasteController(
      repository: repository,
      questId: 2,
      minigameId: 8,
      random: Random(1),
      elapsedMilliseconds: () => now,
    );
    addTearDown(game.dispose);
    await game.start();
    final first = game.target;
    game.collect(first);
    game.collect(first);
    expect(game.score, 1);
    expect(game.target.cell, isNot(first.cell));
    now = 1400;
    final expired = game.target;
    game.collect(expired);
    expect(game.score, 1);
    game.tick();
    expect(game.target.sequence, 2);
    now = 20000;
    game.collect(game.target);
    expect(game.score, 1);
    game.tick();
    await Future<void>.delayed(Duration.zero);
    expect(game.phase, WastePhase.result);
    expect(repository.scores, [1]);
    expect(game.result!.successful, isFalse);
  });

  test(
    'failed result retries the same attempt and frozen score, then replays',
    () async {
      var now = 0;
      final repository = FakeMinigames()..failFinish = true;
      final game = CollectWasteController(
        repository: repository,
        questId: 2,
        minigameId: 8,
        elapsedMilliseconds: () => now,
      );
      addTearDown(game.dispose);
      await game.start();
      game.collect(game.target);
      game.collect(game.target);
      now = 20000;
      game.tick();
      await Future<void>.delayed(Duration.zero);
      expect(game.phase, WastePhase.error);
      expect(game.action, WasteAction.finish);
      repository.failFinish = false;
      await game.retry();
      await Future<void>.delayed(Duration.zero);
      expect(repository.starts, 1);
      expect(repository.scores, [2, 2]);
      expect(game.result!.score, 2);
      expect(game.reward, (ecopoints: 0, gems: 0));
      await game.replay();
      expect(repository.starts, 2);
      expect(game.phase, WastePhase.playing);
      expect(game.score, 0);
    },
  );

  test('leaving retries a failed cancellation before closing', () async {
    final repository = FakeMinigames()..failCancel = true;
    final game = CollectWasteController(
      repository: repository,
      questId: 2,
      minigameId: 8,
    );
    addTearDown(game.dispose);
    await game.start();
    await game.back();
    expect(game.phase, WastePhase.error);
    expect(game.action, WasteAction.cancel);
    repository.failCancel = false;
    await game.retry();
    expect(game.phase, WastePhase.closed);
    expect(repository.cancellations, 2);
    expect(repository.scores, isEmpty);
  });

  test('unknown games never create attempts', () async {
    final repository = FakeMinigames()..url = '/games/other';
    final game = CollectWasteController(
      repository: repository,
      questId: 2,
      minigameId: 8,
    );
    addTearDown(game.dispose);
    await game.start();
    expect(game.phase, WastePhase.unsupported);
    expect(repository.starts, 0);
  });

  testWidgets('mission detail opens the game and back cancels its attempt', (
    tester,
  ) async {
    final repository = FakeQuests();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: QuestDetailsPage(
          quest: const Quest(
            id: 2,
            title: 'Recoge residuos',
            description: 'Limpia el parque',
            theme: 'MINIGAME',
            type: 'MINIGAME',
            minigameId: 8,
          ),
          repository: repository,
        ),
      ),
    );
    await tester.tap(find.text('Iniciar minijuego'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Quedan 20 s'), findsOneWidget);
    expect(repository.minigames.starts, 1);
    final waste = find.byWidgetPredicate(
      (w) => w is InkWell && w.key == const ValueKey('waste-0'),
    );
    await tester.tap(waste);
    await tester.pump();
    expect(find.text('Puntaje de la partida: 1'), findsOneWidget);
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);
    expect(repository.minigames.cancellations, 1);
  });
}

class FakeQuests extends QuestRepository {
  FakeQuests() : super(sessionRepository: TestSessions());
  final _fakeMinigames = FakeMinigames();
  @override
  FakeMinigames get minigames => _fakeMinigames;
}

class FakeMinigames extends MinigameRepository {
  FakeMinigames() : super(sessionRepository: TestSessions());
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
