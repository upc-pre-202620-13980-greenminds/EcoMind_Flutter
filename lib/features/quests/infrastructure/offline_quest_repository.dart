import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../domain/collaborative_quest_repository.dart';
import '../domain/family_plan_repository.dart';
import '../domain/quest.dart';
import '../domain/quest_exception.dart';
import '../domain/quest_filters.dart';
import '../domain/quest_repository.dart';
import '../domain/quest_synchronization_repository.dart';
import 'local/quest_offline_dao.dart';
import 'mappers/quest_mapper.dart';
import 'quests_request_guard.dart';
import 'remote/minigame_reward_api.dart';

/// Serializes local writes and compares replay snapshots before committing, so
/// network requests never block checkbox edits or erase more recent answers.
/// Only already-started individual CHECKBOX executions can be edited offline.
class OfflineQuestRepository
    implements QuestRepository, QuestSynchronizationRepository {
  OfflineQuestRepository({
    required this.remote,
    required this.sessions,
    required this.cache,
    required this.rewards,
  });
  final QuestRepository remote;
  final SessionRepository sessions;
  final QuestOfflineDao cache;
  final MinigameRewardApi rewards;
  Future<void> _tail = Future.value();
  Future<void>? _syncing;
  final _changes = StreamController<void>.broadcast();
  @override
  Stream<void> get changes => _changes.stream;
  Future<void> dispose() => _changes.close();

  Future<T> _locked<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<Session> _session() async =>
      await sessions.getSession() ??
      (throw const QuestException(QuestError.sessionExpired));

  Future<void> _ensureSession(Session expected) async {
    final current = await sessions.getSession();
    if (current?.accountId != expected.accountId ||
        current?.accessToken != expected.accessToken) {
      throw const QuestException(QuestError.sessionExpired);
    }
  }

  bool _retryable(Object error) =>
      error is QuestException && error.error == QuestError.connection;

  Map<String, dynamic> _records(Map<String, dynamic> data) =>
      data.putIfAbsent('records', () => <String, dynamic>{})
          as Map<String, dynamic>;

  void _remember(Map<String, dynamic> data, Map<String, dynamic> record) {
    final assignment = _details(record).assignment!;
    _records(data)['${assignment.id}'] = record;
    // Seed the lists too: starting a quest must make it reachable offline even
    // when the user has never opened the progress screen before.
    for (final key in ['pending', 'progress']) {
      final rows = data.putIfAbsent(key, () => <dynamic>[]) as List;
      rows.removeWhere((row) => row['assignment']['id'] == assignment.id);
      if (key == 'progress' || assignment.isPending) {
        rows.add({
          'quest': record['quest'],
          'assignment': _assignmentJson(assignment),
        });
      }
    }
  }

  @override
  FamilyPlanRepository get familyPlans => remote.familyPlans;
  @override
  CollaborativeQuestRepository get collaborative => remote.collaborative;
  @override
  void invalidateCatalog() => remote.invalidateCatalog();
  @override
  void invalidateProgress() => remote.invalidateProgress();

  Future<T> _read<T>(
    String key,
    Future<T> Function() fetch,
    dynamic Function(T) encode,
    T Function(dynamic) decode,
  ) => _locked(() async {
    final session = await _session();
    final data = await cache.read(session.accountId);
    if (!session.isExpired(DateTime.now())) {
      try {
        final value = await fetch();
        await _ensureSession(session);
        data[key] = encode(value);
        await cache.write(session.accountId, data);
        return value;
      } catch (error) {
        if (!_retryable(error)) rethrow;
        if (!data.containsKey(key)) rethrow;
      }
    }
    if (!data.containsKey(key)) {
      throw const QuestException(QuestError.connection);
    }
    await _ensureSession(session);
    return decode(data[key]);
  });

  @override
  Future<List<Quest>> getCatalog() => _read(
    'catalog',
    remote.getCatalog,
    (quests) => quests.map(_questJson).toList(),
    (json) => (json as List).map((q) => questFromJson(q)).toList(),
  );

  @override
  Future<Quest> getQuest(int questId) => _read(
    'quest:$questId',
    () => remote.getQuest(questId),
    _questJson,
    (q) => questFromJson(q),
  );

  @override
  Future<List<Quest>> search(
    String title, {
    QuestFilters filters = const QuestFilters(),
  }) async {
    try {
      return await remote.search(title, filters: filters);
    } catch (error) {
      if (!_retryable(error)) rethrow;
      return (await getCatalog())
          .where(
            (q) =>
                q.type != 'FAMILY' &&
                q.title.toLowerCase().contains(title.trim().toLowerCase()) &&
                filters.matches(q),
          )
          .toList();
    }
  }

  @override
  Future<List<Quest>> searchFamily(String title) => remote.searchFamily(title);
  @override
  Future<QuestAssignment> familyAssignment(int questId, int sessionId) =>
      remote.familyAssignment(questId, sessionId);

  @override
  Future<List<PendingQuest>> getPending() async {
    final owner = await _session();
    final pending = await _read<List<PendingQuest>>(
      'pending',
      remote.getPending,
      (items) => items
          .map(
            (e) => {
              'quest': _questJson(e.quest),
              'assignment': _assignmentJson(e.assignment),
            },
          )
          .toList(),
      (json) => (json as List)
          .map(
            (e) => (
              quest: questFromJson(e['quest']),
              assignment: assignmentFromJson(e['assignment']),
            ),
          )
          .toList(),
    );
    // Prepare started executions while online, as Android does (bounded to 12).
    for (final entry
        in pending.where((e) => e.quest.type == 'ACTIVITIES').take(12)) {
      try {
        await _ensureSession(owner);
        await getDetails(entry.quest, assignmentId: entry.assignment.id);
      } on QuestException {
        break;
      }
    }
    return _locked(() async {
      await _ensureSession(owner);
      final session = await _session();
      final data = await cache.read(session.accountId);
      final records = _records(data);
      final result = pending
          .map((entry) {
            final record = records['${entry.assignment.id}'];
            return record == null
                ? entry
                : (
                    quest: entry.quest,
                    assignment: _details(record).assignment!,
                  );
          })
          .where((e) => e.assignment.status != 'COMPLETED')
          .toList();
      for (final record in records.values) {
        if (record['sync'] != 'PENDING' &&
            record['sync'] != 'REJECTED' &&
            record['sync'] != 'EDITED') {
          continue;
        }
        final assignment = _details(record).assignment!;
        if (!result.any((e) => e.assignment.id == assignment.id)) {
          result.add((
            quest: questFromJson(record['quest']),
            assignment: assignment,
          ));
        }
      }
      await _ensureSession(owner);
      return result;
    });
  }

  @override
  Future<List<QuestProgressEntry>> getProgress() async {
    final owner = await _session();
    final progress = await _read<List<QuestProgressEntry>>(
      'progress',
      remote.getProgress,
      (items) => items
          .map(
            (e) => {
              'quest': e.quest == null ? null : _questJson(e.quest!),
              'assignment': _assignmentJson(e.assignment),
            },
          )
          .toList(),
      (json) => (json as List)
          .map(
            (e) => (
              quest: e['quest'] == null ? null : questFromJson(e['quest']),
              assignment: assignmentFromJson(e['assignment']),
            ),
          )
          .toList(),
    );
    return _locked(() async {
      await _ensureSession(owner);
      final session = await _session();
      final records = _records(await cache.read(session.accountId));
      final result = {for (final entry in progress) entry.assignment.id: entry};
      for (final record in records.values) {
        final details = _details(record);
        if (record['sync'] == null &&
            result.containsKey(details.assignment!.id)) {
          continue;
        }
        result[details.assignment!.id] = (
          quest: questFromJson(record['quest']),
          assignment: details.assignment!,
        );
      }
      await _ensureSession(owner);
      return result.values.toList();
    });
  }

  @override
  Future<QuestDetails> getDetails(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
    int? expectedSessionId,
  }) => _locked(() async {
    // Family/collaborative executions must always use their server protocol.
    if (quest.type != 'ACTIVITIES' || expectedSessionId != null) {
      return remote.getDetails(
        quest,
        assignmentId: assignmentId,
        knownAssignment: knownAssignment,
        expectedSessionId: expectedSessionId,
      );
    }
    final session = await _session();
    final data = await cache.read(session.accountId);
    final records = _records(data);
    final matches = records.values
        .where(
          (r) =>
              r['quest']['id'] == quest.id &&
              (assignmentId == null || r['assignment']['id'] == assignmentId),
        )
        .toList();
    final saved = matches.isEmpty ? null : matches.last;
    await _ensureSession(session);
    if (saved != null && saved['sync'] != null) return _details(saved);
    if (!session.isExpired(DateTime.now())) {
      try {
        final details = await remote.getDetails(
          quest,
          assignmentId: assignmentId,
          knownAssignment: knownAssignment,
        );
        await _ensureSession(session);
        if (_eligible(quest, details) &&
            details.assignment!.userId == session.accountId) {
          final record = _record(quest, details);
          _remember(data, record);
          await cache.write(session.accountId, data);
          return _details(record);
        } else if (saved != null) {
          records.remove('${saved['assignment']['id']}');
          await cache.write(session.accountId, data);
        }
        return details;
      } catch (error) {
        if (!_retryable(error) || saved == null) rethrow;
      }
    }
    if (saved != null) return _details(saved);
    throw const QuestException(QuestError.connection);
  });

  @override
  Future<QuestAssignment> start(int questId) => remote.start(questId);

  @override
  Future<QuestActivitySubmission> submit(
    int activityId,
    Map<String, Object> value,
  ) => _locked(() async {
    final session = await _session();
    final data = await cache.read(session.accountId);
    final matches = _records(data).values
        .where(
          (r) => (r['activities'] as List).any(
            (a) => a['assignmentId'] == activityId,
          ),
        )
        .toList();
    if (matches.isEmpty || value.length != 1 || value['checked'] is! bool) {
      return remote.submit(activityId, value);
    }
    final record = matches.single as Map<String, dynamic>;
    if (record['sync'] == 'PENDING' ||
        record['sync'] == 'REJECTED' ||
        _details(record).assignment?.isPending != true) {
      throw const QuestException(QuestError.invalidState);
    }
    final checked = value['checked'] as bool;
    final activities = record['activities'] as List;
    for (final activity in activities) {
      if (activity['assignmentId'] == activityId) {
        activity['isComplete'] = checked;
      }
    }
    final progress =
        activities.where((a) => a['isComplete'] == true).length *
        100 /
        activities.length;
    record['assignment']['progress'] = progress;
    record['assignment']['status'] = progress == 100
        ? 'READY_TO_COMPLETE'
        : 'IN_PROGRESS';
    (record['changes'] as Map<String, dynamic>)['$activityId'] = checked;
    record['sync'] = 'EDITED';
    await cache.write(session.accountId, data);
    _changes.add(null);
    return (
      assignment: _details(record).assignment!,
      isComplete: checked,
      response: null,
    );
  });

  @override
  Future<void> finish(int assignmentId) => _locked(() async {
    final session = await _session();
    final data = await cache.read(session.accountId);
    final record = _records(data)['$assignmentId'];
    if (record == null) return remote.finish(assignmentId);
    if (record['sync'] == 'REJECTED' ||
        record['assignment']['status'] != 'READY_TO_COMPLETE') {
      throw const QuestException(QuestError.invalidState);
    }
    record['sync'] = 'PENDING';
    await cache.write(session.accountId, data);
    _changes.add(null);
  });

  /// Called on resume and periodically while the app is active. The durable
  /// outbox survives restarts; no server writes occur with an expired session.
  @override
  Future<void> synchronize() async {
    final running = _syncing;
    if (running != null) return running;
    final task = _synchronize();
    _syncing = task;
    try {
      await task;
    } finally {
      _syncing = null;
    }
  }

  Future<void> _commit(
    Session session,
    String expected,
    Map<String, dynamic> updated,
  ) => _locked(() async {
    await _ensureSession(session);
    final latest = await cache.read(session.accountId);
    final id = '${updated['assignment']['id']}';
    if (jsonEncode(_records(latest)[id]) != expected) return;
    _remember(latest, updated);
    await cache.write(session.accountId, latest);
  });

  Future<void> _synchronize() async {
    final session = await sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) return;
    final data = await _locked(() => cache.read(session.accountId));
    for (final record in _records(data).values.toList()) {
      if (record['sync'] != 'EDITED' && record['sync'] != 'PENDING') continue;
      final expected = jsonEncode(record);
      Future<void> checkSession() async {
        final current = await sessions.getSession();
        if (current?.accountId != session.accountId ||
            current?.accessToken != session.accessToken ||
            current!.isExpired(DateTime.now())) {
          throw const QuestException(QuestError.sessionExpired);
        }
      }

      try {
        await checkSession();
        remote.invalidateProgress();
        final quest = questFromJson(record['quest']);
        final id = record['assignment']['id'] as int;
        var fresh = await remote.getDetails(quest, assignmentId: id);
        await checkSession();
        if (fresh.assignment?.id != id ||
            fresh.assignment?.questId != quest.id ||
            fresh.assignment?.userId != session.accountId ||
            fresh.assignment?.collaborativeSessionId != null) {
          throw const QuestException(QuestError.invalidState);
        }
        if (fresh.assignment!.isPending) {
          if (!_eligible(quest, fresh)) {
            throw const QuestException(QuestError.invalidState);
          }
          for (final change
              in (record['changes'] as Map<String, dynamic>).entries) {
            await checkSession();
            final checks = fresh.activities.where(
              (a) => a.assignmentId == int.parse(change.key),
            );
            if (checks.length != 1 || checks.single.type != 'CHECKBOX') {
              throw const QuestException(QuestError.invalidState);
            }
            if (checks.single.isComplete != change.value) {
              await remote.submit(int.parse(change.key), {
                'checked': change.value as bool,
              });
            }
          }
          remote.invalidateProgress();
          await checkSession();
          fresh = await remote.getDetails(quest, assignmentId: id);
          await checkSession();
          if (record['sync'] == 'PENDING') {
            if (fresh.assignment?.status != 'READY_TO_COMPLETE') {
              throw const QuestException(QuestError.invalidState);
            }
            await checkSession();
            await remote.finish(id);
            remote.invalidateProgress();
            await checkSession();
            fresh = await remote.getDetails(quest, assignmentId: id);
            await checkSession();
          }
        }
        if (record['sync'] == 'PENDING' &&
                fresh.assignment?.status != 'COMPLETED' ||
            fresh.assignment?.isPending != true &&
                fresh.assignment?.status != 'COMPLETED') {
          throw const QuestException(QuestError.invalidState);
        }
        await checkSession();
        final updated = _record(quest, fresh);
        // Completed executions stay visible until the UI has seen confirmation.
        updated['sync'] = null;
        if (record['sync'] == 'PENDING') {
          final reward = await _confirmedReward(session, fresh.assignment!);
          await checkSession();
          updated['sync'] = reward == null ? 'PENDING' : 'CONFIRMED';
          if (reward != null) {
            updated['assignment']['confirmedEcopoints'] = reward.ecopoints;
            updated['assignment']['confirmedGems'] = reward.gems;
          }
        } else if (fresh.assignment?.status == 'COMPLETED') {
          updated['sync'] = 'CONFIRMED';
        }
        await _commit(session, expected, updated);
        remote.invalidateProgress();
      } on QuestException catch (error) {
        if (error.error == QuestError.sessionExpired) return;
        if (_retryable(error) || error.error == QuestError.unknown) return;
        await _ensureSession(session);
        record['sync'] = 'REJECTED';
        await _commit(session, expected, record);
      }
    }
  }

  Future<({int ecopoints, int gems})?> _confirmedReward(
    Session session,
    QuestAssignment assignment,
  ) async {
    final date = assignment.endDate;
    if (date == null) return null;
    // Android queries the completion day in America/Lima (UTC-5).
    final from = DateTime.utc(date.year, date.month, date.day, 5);
    final bytes = md5
        .convert(utf8.encode('quest-user:${assignment.id}'))
        .bytes
        .toList();
    bytes[6] = (bytes[6] & 15) | 48;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final executionId =
        '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
    var page = 0;
    while (true) {
      final result = await guardQuestsRequest(sessions, (current) {
        if (current.accountId != session.accountId ||
            current.accessToken != session.accessToken) {
          throw const QuestException(QuestError.sessionExpired);
        }
        return rewards.history(
          current.accessToken,
          from: from,
          to: from.add(const Duration(days: 1)),
          page: page++,
        );
      });
      for (final entry in result['items'] as List) {
        if (entry['source']['type'] == 'QUEST' &&
            entry['source']['executionId'] == executionId) {
          final reward = entry['grantedReward'];
          return (
            ecopoints: reward['ecopoints'] as int,
            gems: reward['gems'] as int,
          );
        }
      }
      if (result['hasNext'] != true) return null;
    }
  }
}

bool _eligible(Quest quest, QuestDetails details) =>
    quest.type == 'ACTIVITIES' &&
    details.assignment?.isPending == true &&
    details.assignment?.collaborativeSessionId == null &&
    details.activities.isNotEmpty &&
    details.activities.every(
      (a) => a.type == 'CHECKBOX' && a.assignmentId != null,
    );

Map<String, dynamic> _questJson(Quest q) => {
  'id': q.id,
  'title': q.title,
  'description': q.description,
  'theme': q.theme,
  'type': q.type,
  'age': q.age,
  'time': q.minutes,
  'category': q.category,
  'image': q.imageUrl,
  'ecopoints': q.ecopoints,
  'gemReward': q.gems,
  'minigameId': q.minigameId,
};

Map<String, dynamic> _assignmentJson(QuestAssignment a) => {
  'id': a.id,
  'userId': a.userId,
  'questId': a.questId,
  'status': a.status,
  'progress': a.progress,
  'collaborativeSessionId': a.collaborativeSessionId,
  'endDate': a.endDate?.toIso8601String(),
};

Map<String, dynamic> _record(Quest quest, QuestDetails details) => {
  'quest': _questJson(quest),
  'assignment': _assignmentJson(details.assignment!),
  'activities': details.activities
      .map(
        (a) => {
          'description': a.description,
          'type': a.type,
          'assignmentId': a.assignmentId,
          'isComplete': a.isComplete,
          'minCharacters': a.minCharacters,
          'response': a.response,
        },
      )
      .toList(),
  'changes': <String, dynamic>{},
  'sync': null,
};

QuestDetails _details(dynamic record) {
  // Copy maps so callers cannot mutate the persisted snapshot accidentally.
  final json = jsonDecode(jsonEncode(record)) as Map<String, dynamic>;
  return (
    assignment: assignmentFromJson({
      ...json['assignment'] as Map<String, dynamic>,
      if (json['sync'] == 'PENDING' &&
          json['assignment']['status'] == 'COMPLETED')
        'status': 'READY_TO_COMPLETE',
      'syncStatus': json['sync'] ?? 'SAVED',
    }),
    activities: (json['activities'] as List)
        .map(
          (a) => QuestActivity(
            description: a['description'],
            type: a['type'],
            assignmentId: a['assignmentId'],
            isComplete: a['isComplete'],
            minCharacters: a['minCharacters'],
            response: a['response'],
          ),
        )
        .toList(),
  );
}
