import 'dart:async';
import 'dart:convert';

import 'package:ecomind_parents/core/app_database.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest_exception.dart';
import 'package:ecomind_parents/features/quests/domain/quest_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/local/quest_offline_dao.dart';
import 'package:ecomind_parents/features/quests/infrastructure/offline_quest_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/minigame_reward_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quests_http_client.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'quest_test_dependencies.dart';

const quest = Quest(
  id: 2,
  title: 'Agua',
  description: 'Checklist',
  theme: 'WATER',
  type: 'ACTIVITIES',
  ecopoints: 10,
  gems: 1,
);

void main() {
  late MemoryCache cache;
  late Sessions sessions;
  late Remote remote;
  late Rewards rewards;
  late OfflineQuestRepository repo;

  OfflineQuestRepository repository() => OfflineQuestRepository(
    remote: remote,
    sessions: sessions,
    cache: cache,
    rewards: rewards,
  );

  setUp(() {
    cache = MemoryCache();
    sessions = Sessions();
    remote = Remote();
    rewards = Rewards();
    repo = repository();
  });

  test('saved checks and completion survive repository recreation', () async {
    await repo.getDetails(quest, assignmentId: 3);
    remote.online = false;
    final edit = await repo.submit(7, {'checked': true});
    expect(edit.assignment.progress, 100);
    expect(edit.assignment.syncStatus, 'EDITED');
    await repo.finish(3);
    repo = repository();
    final saved = await repo.getDetails(quest, assignmentId: 3);
    expect(saved.activities.single.isComplete, isTrue);
    expect(saved.assignment!.status, 'READY_TO_COMPLETE');
    expect(saved.assignment!.syncStatus, 'PENDING');
    await repo.synchronize();
    expect(remote.submissions, 0);
    expect(remote.completions, 0);
  });

  test(
    'replays missing checks once and waits for the granted reward',
    () async {
      await repo.getDetails(quest, assignmentId: 3);
      await repo.submit(7, {'checked': true});
      await repo.finish(3);
      await repo.synchronize();
      expect(remote.submissions, 1);
      expect(remote.completions, 1);
      expect(
        (await repo.getDetails(quest, assignmentId: 3)).assignment!.syncStatus,
        'PENDING',
      );
      expect((await repo.getPending()).single.assignment.syncStatus, 'PENDING');
      rewards.available = true;
      await repo.synchronize();
      final confirmed = (await repo.getDetails(
        quest,
        assignmentId: 3,
      )).assignment!;
      expect(confirmed.syncStatus, 'CONFIRMED');
      expect(confirmed.confirmedEcopoints, 37);
      expect(confirmed.confirmedGems, 4);
      expect(remote.submissions, 1);
      expect(remote.completions, 1);
      expect(rewards.from, DateTime.utc(2026, 11, 13, 5));
      expect(rewards.to, DateTime.utc(2026, 11, 14, 5));
    },
  );

  test('a timed-out completion is reconciled without granting twice', () async {
    await repo.getDetails(quest, assignmentId: 3);
    await repo.submit(7, {'checked': true});
    await repo.finish(3);
    remote.timeoutAfterFinish = true;
    await repo.synchronize();
    rewards.available = true;
    await repo.synchronize();
    expect(remote.completions, 1);
    expect(
      (await repo.getDetails(quest, assignmentId: 3)).assignment!.syncStatus,
      'CONFIRMED',
    );
  });

  test('desired checkbox state is coalesced and already-applied checks are skipped', () async {
    await repo.getDetails(quest, assignmentId: 3);
    await repo.submit(7, {'checked': true});
    await repo.submit(7, {'checked': false});
    await repo.synchronize();
    expect(remote.submissions, 0);
    expect(
      (await repo.getDetails(
        quest,
        assignmentId: 3,
      )).activities.single.isComplete,
      isFalse,
    );
  });

  test(
    'permanent rejection preserves the local answer and stops replay',
    () async {
      await repo.getDetails(quest, assignmentId: 3);
      await repo.submit(7, {'checked': true});
      remote.failure = QuestError.conflict;
      await repo.synchronize();
      final saved = await repo.getDetails(quest, assignmentId: 3);
      expect(saved.assignment!.syncStatus, 'REJECTED');
      expect(saved.activities.single.isComplete, isTrue);
      remote.failure = null;
      await repo.synchronize();
      expect(remote.submissions, 0);
    },
  );

  test(
    'a switched or expired session cannot send another account outbox',
    () async {
      await repo.getDetails(quest, assignmentId: 3);
      await repo.submit(7, {'checked': true});
      final first = sessions.value!;
      sessions.value = Session(
        accountId: 99,
        accessToken: 'other',
        expiresAt: first.expiresAt,
      );
      remote.online = false;
      await expectLater(
        repo.getDetails(quest, assignmentId: 3),
        throwsA(isA<QuestException>()),
      );
      await repo.synchronize();
      sessions.value = Session(
        accountId: 42,
        accessToken: first.accessToken,
        expiresAt: DateTime(2000),
      );
      expect(
        (await repo.getDetails(
          quest,
          assignmentId: 3,
        )).activities.single.isComplete,
        isTrue,
      );
      await repo.synchronize();
      expect(remote.submissions, 0);
      sessions.value = first;
      remote.online = true;
      await repo.synchronize();
      expect(remote.submissions, 1);
    },
  );

  test(
    'an edit arriving during replay is saved without waiting for the response',
    () async {
      await repo.getDetails(quest, assignmentId: 3);
      await repo.submit(7, {'checked': true});
      final gate = Completer<void>();
      remote.submitGate = gate;
      final syncing = repo.synchronize();
      await remote.submitting.future;
      await repo
          .submit(7, {'checked': false})
          .timeout(const Duration(seconds: 1));
      gate.complete();
      await syncing;
      expect(
        (await repo.getDetails(
          quest,
          assignmentId: 3,
        )).activities.single.isComplete,
        isFalse,
      );
      remote.submitGate = null;
      await repo.synchronize();
      expect(remote.checked, isFalse);
    },
  );

  test(
    'completion queued during replay cannot be erased by the earlier edit',
    () async {
      await repo.getDetails(quest, assignmentId: 3);
      await repo.submit(7, {'checked': true});
      final gate = Completer<void>();
      remote.submitGate = gate;
      final syncing = repo.synchronize();
      await remote.submitting.future;
      await repo.finish(3);
      gate.complete();
      await syncing;
      expect(
        (await repo.getDetails(quest, assignmentId: 3)).assignment!.syncStatus,
        'PENDING',
      );
      rewards.available = true;
      await repo.synchronize();
      expect(remote.submissions, 1);
      expect(remote.completions, 1);
      expect(
        (await repo.getDetails(quest, assignmentId: 3)).assignment!.syncStatus,
        'CONFIRMED',
      );
    },
  );

  test(
    'changing account during a request leaves the old account outbox intact',
    () async {
      await repo.getDetails(quest, assignmentId: 3);
      await repo.submit(7, {'checked': true});
      final before = jsonEncode(cache.data[42]);
      final first = sessions.value!;
      final gate = Completer<void>();
      remote.submitGate = gate;
      final syncing = repo.synchronize();
      await remote.submitting.future;
      sessions.value = Session(
        accountId: 99,
        accessToken: 'other',
        expiresAt: first.expiresAt,
      );
      gate.complete();
      await syncing;
      expect(jsonEncode(cache.data[42]), before);
      expect(cache.data[99], isNull);
      sessions.value = first;
      await repo.synchronize();
      expect(remote.submissions, 1);
      expect(
        (await repo.getDetails(quest, assignmentId: 3)).assignment!.syncStatus,
        'SAVED',
      );
    },
  );

  test('a downloaded execution seeds offline progress before the first history visit', () async {
    await repo.getDetails(quest, assignmentId: 3);
    remote.online = false;
    expect((await repo.getProgress()).single.assignment.id, 3);
    expect((await repo.getPending()).single.assignment.id, 3);
  });

  test(
    'offline catalog and pending entries retain the latest local progress',
    () async {
      await repo.getCatalog();
      await repo.getPending();
      await repo.submit(7, {'checked': true});
      remote.online = false;
      expect((await repo.getCatalog()).single.id, quest.id);
      final pending = (await repo.getPending()).single;
      expect(pending.assignment.progress, 100);
      expect(pending.assignment.syncStatus, 'EDITED');
    },
  );

  test(
    'unstarted and WRITE executions cannot acquire an offline outbox',
    () async {
      remote.type = 'WRITE';
      await repo.getDetails(quest, assignmentId: 3);
      remote.online = false;
      await expectLater(
        repo.submit(7, {'text': 'answer'}),
        throwsA(isA<QuestException>()),
      );
      expect(cache.data[42]?['records'], isNull);
      await expectLater(repo.start(2), throwsA(isA<QuestException>()));
    },
  );

  test(
    'pending completion stays out of the celebration until confirmed',
    () async {
      final model = detailsModel(repo, quest, assignmentId: 3);
      addTearDown(model.dispose);
      await model.initialize();
      await model.submit(7, {'checked': true});
      await model.finish();
      expect(model.state.stage, QuestStage.activities);
      expect(model.state.details!.assignment!.syncStatus, 'PENDING');
      expect(model.canFinish, isFalse);
      rewards.available = true;
      await repo.synchronize();
      await model.refresh();
      expect(model.state.stage, QuestStage.finished);
      expect(model.state.details!.assignment!.confirmedEcopoints, 37);
    },
  );
}

class MemoryCache extends QuestOfflineDao {
  MemoryCache() : super(AppDatabase());
  final data = <int, Map<String, dynamic>>{};
  @override
  Future<Map<String, dynamic>> read(int accountId) async =>
      jsonDecode(jsonEncode(data[accountId] ?? <String, dynamic>{}));
  @override
  Future<void> write(int accountId, Map<String, dynamic> value) async {
    data[accountId] = jsonDecode(jsonEncode(value));
  }
}

class Sessions implements SessionRepository {
  Session? value = Session(
    accountId: 42,
    accessToken: 'token',
    expiresAt: DateTime.now().add(const Duration(days: 1)),
  );
  @override
  Future<Session?> getSession() async => value;
  @override
  Future<void> saveSession(Session session) async => value = session;
  @override
  Future<void> clearSession() async => value = null;
}

class Remote extends Fake implements QuestRepository {
  bool online = true,
      checked = false,
      completed = false,
      timeoutAfterFinish = false;
  String type = 'CHECKBOX';
  int submissions = 0, completions = 0;
  QuestError? failure;
  Completer<void>? submitGate;
  final submitting = Completer<void>();
  void check() {
    if (!online) throw const QuestException(QuestError.connection);
    if (failure != null) throw QuestException(failure!);
  }

  QuestAssignment get assignment => QuestAssignment(
    id: 3,
    questId: 2,
    userId: 42,
    status: completed
        ? 'COMPLETED'
        : checked
        ? 'READY_TO_COMPLETE'
        : 'IN_PROGRESS',
    progress: checked ? 100 : 0,
    endDate: completed ? DateTime(2026, 11, 13) : null,
  );
  @override
  void invalidateProgress() {}
  @override
  Future<QuestDetails> getDetails(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
    int? expectedSessionId,
  }) async {
    check();
    return (
      assignment: assignment,
      activities: [
        QuestActivity(
          description: 'Cerrar el caño',
          type: type,
          assignmentId: 7,
          isComplete: checked,
          minCharacters: 1,
        ),
      ],
    );
  }

  @override
  Future<List<Quest>> getCatalog() async {
    check();
    return [quest];
  }

  @override
  Future<List<PendingQuest>> getPending() async {
    check();
    return completed ? [] : [(quest: quest, assignment: assignment)];
  }

  @override
  Future<List<QuestProgressEntry>> getProgress() async {
    check();
    return [(quest: quest, assignment: assignment)];
  }

  @override
  Future<QuestAssignment> start(int questId) async {
    check();
    return assignment;
  }

  @override
  Future<QuestActivitySubmission> submit(
    int id,
    Map<String, Object> value,
  ) async {
    check();
    if (!submitting.isCompleted) submitting.complete();
    await submitGate?.future;
    submissions++;
    checked = value['checked'] == true;
    return (assignment: assignment, isComplete: checked, response: null);
  }

  @override
  Future<void> finish(int id) async {
    check();
    completions++;
    completed = true;
    if (timeoutAfterFinish) throw const QuestException(QuestError.connection);
  }
}

class Rewards extends MinigameRewardApi {
  Rewards() : super(client: QuestsHttpClient());
  bool available = false;
  DateTime? from, to;
  @override
  Future<Map<String, dynamic>> history(
    String token, {
    required DateTime from,
    required DateTime to,
    required int page,
  }) async {
    this.from = from;
    this.to = to;
    return {
      'items': [
        if (available)
          {
            'source': {
              'type': 'QUEST',
              'executionId': 'c6305c71-484a-38a3-a39f-77b34dac1590',
            },
            'grantedReward': {'ecopoints': 37, 'gems': 4},
          },
      ],
      'hasNext': false,
    };
  }
}
