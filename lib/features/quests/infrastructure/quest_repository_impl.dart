import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../domain/quest.dart';
import '../domain/quest_filters.dart';
import '../domain/quest_repository.dart';
import '../domain/family_plan_repository.dart';
import '../domain/collaborative_quest_repository.dart';
import '../domain/quest_exception.dart';
import 'family_plan_repository_impl.dart';
import 'collaborative_quest_repository_impl.dart';
import 'mappers/quest_mapper.dart';
import 'quests_request_guard.dart';
import 'remote/quest_api.dart';
import 'remote/quests_http_client.dart';

class QuestRepositoryImpl implements QuestRepository {
  QuestRepositoryImpl({
    required SessionRepository sessionRepository,
    QuestApi? api,
    FamilyPlanRepository Function()? familyPlans,
    this._collaborative,
  }) : _sessions = sessionRepository,
       api = api ?? QuestApi(client: QuestsHttpClient()),
       _familyFactory = familyPlans;
  final QuestApi api;
  final FamilyPlanRepository Function()? _familyFactory;
  final CollaborativeQuestRepository? _collaborative;

  final SessionRepository _sessions;

  final _familyAssignments = <(int, int, int), int>{};
  @override
  void invalidateCatalog() {
    api.invalidateCatalog();
    _titleSearch = null;
  }

  @override
  void invalidateProgress() => api.invalidateProgress();
  @override
  late final FamilyPlanRepository familyPlans =
      _familyFactory?.call() ??
      FamilyPlanRepositoryImpl(sessions: _sessions, quests: this);
  @override
  late final CollaborativeQuestRepository collaborative =
      _collaborative ??
      CollaborativeQuestRepositoryImpl(sessionRepository: _sessions);
  static const _searchCacheDuration = Duration(minutes: 2);
  ({
    String title,
    String? questType,
    DateTime expires,
    Future<List<Quest>> data,
  })?
  _titleSearch;

  @override
  Future<List<Quest>> getCatalog() async {
    final data = await _request('/quests') as List<dynamic>;
    return data.cast<Map<String, dynamic>>().map(questFromJson).toList();
  }

  @override
  Future<Quest> getQuest(int questId) async =>
      questFromJson(await _request('/quests/$questId'));

  @override
  Future<List<Quest>> search(
    String title, {
    QuestFilters filters = const QuestFilters(),
  }) async {
    return (await _searchByTitle(title))
        .where((quest) => quest.type != 'FAMILY' && filters.matches(quest))
        .toList();
  }

  int? _titleAccount;
  Future<List<Quest>> _searchByTitle(String title, {String? questType}) async {
    final account = await guardQuestsRequest(
      _sessions,
      (s) async => s.accountId,
    );
    if (_titleAccount != account) _titleSearch = null;
    _titleAccount = account;
    final now = DateTime.now();
    final cached = _titleSearch;
    if (cached != null &&
        cached.title == title &&
        cached.questType == questType &&
        now.isBefore(cached.expires)) {
      return cached.data;
    }
    final data =
        _request(
          '/quests/search',
          query: {'title': title, 'questType': ?questType},
        ).then(
          (json) => (json as List)
              .cast<Map<String, dynamic>>()
              .map(questFromJson)
              .toList(),
        );
    _titleSearch = (
      title: title,
      questType: questType,
      expires: now.add(_searchCacheDuration),
      data: data,
    );
    try {
      return await data;
    } catch (_) {
      if (identical(_titleSearch?.data, data)) _titleSearch = null;
      rethrow;
    }
  }

  @override
  Future<List<Quest>> searchFamily(String title) async => (await _searchByTitle(
    title.trim(),
    questType: 'FAMILY',
  )).where((q) => q.type == 'FAMILY').toList();

  @override
  Future<QuestAssignment> familyAssignment(int questId, int sessionId) async {
    final accountId = (await _sessions.getSession())?.accountId;
    if (accountId == null) {
      throw const QuestException(QuestError.sessionExpired);
    }
    final key = (accountId, questId, sessionId);
    final knownId = _familyAssignments[key];
    if (knownId != null) return (await _findAssignment(questId, knownId))!;
    final assignments = {
      for (final assignment in await _progressAssignments())
        assignment.id: assignment,
    }.values;
    final assignment = assignments.singleWhere(
      (a) => a.questId == questId && a.collaborativeSessionId == sessionId,
    );
    _familyAssignments[key] = assignment.id;
    return assignment;
  }

  @override
  Future<List<PendingQuest>> getPending() async {
    // Reading IN_PROGRESS also lets the backend update the daily quest.
    final inProgress = await _byStatus('IN_PROGRESS');
    final ready = await _byStatus('READY_TO_COMPLETE');
    final assignments = [...inProgress, ...ready]
      ..sort((a, b) => b.id.compareTo(a.id));

    PendingQuest? daily;
    PendingQuest? regular;
    const batchSize = 4;
    for (var index = 0; index < assignments.length; index += batchSize) {
      final batch = await Future.wait(
        assignments.skip(index).take(batchSize).map((assignment) async {
          final data = await _request(
            '/quests/${assignment.questId}',
            allowNotFound: true,
          );
          return data == null
              ? null
              : (quest: questFromJson(data), assignment: assignment);
        }),
      );
      for (final pending in batch.nonNulls) {
        if (pending.quest.isDaily) {
          daily ??= pending;
        } else if (pending.quest.type != 'FAMILY') {
          regular ??= pending;
        }
      }
      if (daily != null && regular != null) break;
    }
    return [?regular, ?daily];
  }

  @override
  Future<List<QuestProgressEntry>> getProgress() async {
    // The active lookup initializes today's daily quest before reading history.
    final (assignmentsByStatus, catalog) = await (
      _progressAssignments(),
      getCatalog(),
    ).wait;
    final assignments = {
      for (final assignment in assignmentsByStatus) assignment.id: assignment,
    }.values;
    final quests = {for (final quest in catalog) quest.id: quest};
    final questIds = assignments
        .map((assignment) => assignment.questId)
        .toSet()
        .where((id) => !quests.containsKey(id))
        .toList();
    const batchSize = 4;
    for (var index = 0; index < questIds.length; index += batchSize) {
      final batch = await Future.wait(
        questIds.skip(index).take(batchSize).map((id) async {
          final data = await _request('/quests/$id', allowNotFound: true);
          return data == null ? null : questFromJson(data);
        }),
      );
      for (final quest in batch.nonNulls) {
        quests[quest.id] = quest;
      }
    }

    return [
      for (final assignment in assignments)
        (quest: quests[assignment.questId], assignment: assignment),
    ];
  }

  Future<List<QuestAssignment>> _progressAssignments() async {
    final active = await _byStatus('IN_PROGRESS');
    final (ready, completed) = await (
      _byStatus('READY_TO_COMPLETE'),
      _byStatus('COMPLETED'),
    ).wait;
    return [...active, ...ready, ...completed];
  }

  @override
  Future<QuestDetails> getDetails(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
    int? expectedSessionId,
  }) async {
    final (assignment, activityData, savedActivities) = await (
      knownAssignment == null
          ? _findAssignment(quest.id, assignmentId)
          : Future.value(knownAssignment),
      _request('/activities/quest/${quest.id}'),
      _savedActivities(knownAssignment?.id ?? assignmentId),
    ).wait;
    if (expectedSessionId != null &&
        (assignment?.collaborativeSessionId != expectedSessionId ||
            assignment?.questId != quest.id)) {
      throw StateError('Assignment does not belong to this family plan');
    }
    final rows = (activityData as List).cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));
    final saved = <int, Map<String, dynamic>>{};
    if (assignment != null) {
      final items = savedActivities ?? (await _savedActivities(assignment.id))!;
      for (final item in items.cast<Map<String, dynamic>>()) {
        if (expectedSessionId != null &&
            (item['collaborativeSessionId'] != expectedSessionId ||
                item['questUserId'] != assignment.id)) {
          throw StateError(
            'Activity does not belong to this family plan assignment',
          );
        }
        saved[item['activityId'] as int] = item;
      }
    }
    return (
      assignment: assignment,
      activities: rows.map((row) {
        final item = saved[row['id']];
        final config = item?['activityConfiguration'] as Map<String, dynamic>?;
        final prompt = item?['activityDescription'] as String?;
        return QuestActivity(
          description: prompt == null || prompt.trim().isEmpty
              ? row['description'] as String
              : prompt,
          type: row['type'] as String,
          assignmentId: item?['id'] as int?,
          isComplete: ((item?['progress'] as num?) ?? 0) >= 100,
          minCharacters: (config?['minCharacters'] as int?) ?? 1,
          response: item?['responseText'] as String?,
        );
      }).toList(),
    );
  }

  Future<List<dynamic>?> _savedActivities(int? assignmentId) async {
    if (assignmentId == null) return null;
    return await _request('/activity-users/quest-user/$assignmentId') as List;
  }

  Future<QuestAssignment?> _findAssignment(
    int questId,
    int? assignmentId,
  ) async {
    final data = await _request(
      assignmentId == null
          ? '/quest-users/me/quest/$questId'
          : '/quest-users/$assignmentId',
      allowNotFound: assignmentId == null,
    );
    return data == null ? null : assignmentFromJson(data);
  }

  @override
  Future<QuestAssignment> start(int questId) async {
    final data = await _request('/quest-users', body: {'questId': questId});
    return assignmentFromJson(data);
  }

  @override
  Future<({QuestAssignment assignment, bool isComplete, String? response})>
  submit(int activityId, Map<String, Object> value) async {
    final data = await _request(
      '/activity-users/$activityId/submit',
      body: {'data': value},
    ) as Map<String, dynamic>;
    final assignment = assignmentFromJson(
      await _request('/quest-users/${data['questUserId']}'),
    );
    return (
      assignment: assignment,
      isComplete: (data['progress'] as num) >= 100,
      response: data['responseText'] as String?,
    );
  }

  @override
  Future<void> finish(int assignmentId) async {
    await _request('/quest-users/$assignmentId/complete', body: const {});
  }

  Future<List<QuestAssignment>> _byStatus(String status) async {
    final data = await _request('/quest-users/me/status/$status') as List;
    return data.cast<Map<String, dynamic>>().map(assignmentFromJson).toList();
  }

  Future<dynamic> _request(
    String path, {
    Map<String, String>? query,
    Map<String, Object>? body,
    bool allowNotFound = false,
  }) => guardQuestsRequest(
    _sessions,
    (s) => api.request(
      s.accessToken,
      path,
      accountId: s.accountId,
      query: query,
      body: body,
      allowNotFound: allowNotFound,
    ),
  );
}
