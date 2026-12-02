import 'dart:async';

import 'package:ecomind_parents/features/quests/application/quest_sync_coordinator.dart';
import 'package:ecomind_parents/features/quests/application/synchronize_quests_use_case.dart';
import 'package:ecomind_parents/features/quests/domain/quest_synchronization_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_sync_lifecycle.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SyncRepository repository;
  late QuestSyncCoordinator coordinator;

  setUp(() {
    repository = SyncRepository();
    coordinator = QuestSyncCoordinator(
      synchronizeQuests: SynchronizeQuestsUseCase(repository: repository),
    );
  });

  tearDown(() async {
    coordinator.dispose();
    await repository.events.close();
  });

  testWidgets('start, changes and retries synchronize through the use case', (
    tester,
  ) async {
    coordinator.start();
    await tester.pump();
    expect(repository.calls, 1);
    coordinator.start();
    await tester.pump();
    expect(repository.calls, 1);

    repository.events.add(null);
    await tester.pump();
    expect(repository.calls, 2);
    await tester.pump(const Duration(seconds: 30));
    expect(repository.calls, 3);

    coordinator.stop();
    repository.events.add(null);
    await tester.pump(const Duration(seconds: 30));
    expect(repository.calls, 3);
    expect(repository.events.hasListener, isFalse);

    coordinator.start();
    await tester.pump();
    expect(repository.calls, 4);
    coordinator.dispose();
    coordinator.start();
    await tester.pump(const Duration(seconds: 30));
    expect(repository.calls, 4);
  });

  testWidgets(
    'an in-flight request is not duplicated and failure permits retry',
    (tester) async {
      final pending = Completer<void>();
      repository.request = () => pending.future;
      coordinator.start();
      repository.events.add(null);
      await tester.pump(const Duration(seconds: 30));
      expect(repository.calls, 1);

      pending.completeError(StateError('simulated unavailable network'));
      await tester.pump();
      repository.request = () async {};
      await tester.pump(const Duration(seconds: 30));
      expect(repository.calls, 2);
      coordinator.stop();
    },
  );

  testWidgets(
    'the lifecycle adapter pauses, resumes and releases the coordinator',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        QuestSyncLifecycle(coordinator: coordinator, child: const SizedBox()),
      );
      expect(repository.calls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      repository.events.add(null);
      await tester.pump(const Duration(seconds: 30));
      expect(repository.calls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(repository.calls, 2);

      await tester.pumpWidget(const SizedBox());
      repository.events.add(null);
      await tester.pump(const Duration(seconds: 30));
      expect(repository.calls, 2);
      expect(repository.events.hasListener, isFalse);
    },
  );
}

class SyncRepository implements QuestSynchronizationRepository {
  final events = StreamController<void>.broadcast();
  int calls = 0;
  Future<void> Function() request = () async {};

  @override
  Stream<void> get changes => events.stream;

  @override
  Future<void> synchronize() {
    calls++;
    return request();
  }
}
