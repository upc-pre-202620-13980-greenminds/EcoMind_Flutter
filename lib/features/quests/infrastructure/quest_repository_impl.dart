import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../domain/quest.dart';
import '../domain/quest_filters.dart';
import '../domain/quest_repository.dart';
import 'mappers/quest_mapper.dart';
import 'quests_request_guard.dart';
import 'remote/quest_api.dart';

class QuestRepositoryImpl implements QuestRepository {
  QuestRepositoryImpl({required this.api, required this.sessionRepository});
  final QuestApi api;
  final SessionRepository sessionRepository;
  ({int accountId, String title, DateTime expires, Future<List<Quest>> data})?
  _titleSearch;

  @override
  Future<List<Quest>> getCatalog() => guardQuestsRequest(
    sessionRepository,
    (s) async =>
        (await api.catalog(s.accessToken))
            .map((e) => questFromJson(e))
            .toList(),
  );

  @override
  Future<List<Quest>> search(
    String title, {
    QuestFilters filters = const QuestFilters(),
  }) => guardQuestsRequest(sessionRepository, (s) async {
    final cached = _titleSearch;
    late Future<List<Quest>> data;
    if (cached != null &&
        cached.accountId == s.accountId &&
        cached.title == title &&
        DateTime.now().isBefore(cached.expires)) {
      data = cached.data;
    } else {
      data = api
          .search(s.accessToken, title)
          .then((rows) => rows.map((e) => questFromJson(e)).toList());
      _titleSearch = (
        accountId: s.accountId,
        title: title,
        expires: DateTime.now().add(const Duration(minutes: 2)),
        data: data,
      );
    }
    try {
      return (await data)
          .where((q) => q.type != 'FAMILY' && filters.matches(q))
          .toList();
    } catch (_) {
      if (identical(_titleSearch?.data, data)) _titleSearch = null;
      rethrow;
    }
  });

  Future<List<QuestAssignment>> _assignments(
    String token,
    String status,
  ) async => (await api.assignments(
    token,
    status,
  )).map((e) => assignmentFromJson(e)).toList();

  @override
  Future<List<PendingQuest>> getPending() =>
      guardQuestsRequest(sessionRepository, (s) async {
        // Reading active assignments also initializes today's daily quest.
        final active = await _assignments(s.accessToken, 'IN_PROGRESS');
        final ready = await _assignments(s.accessToken, 'READY_TO_COMPLETE');
        final assignments = [...active, ...ready]
          ..sort((a, b) => b.id.compareTo(a.id));
        PendingQuest? daily;
        PendingQuest? regular;
        for (var i = 0; i < assignments.length; i += 4) {
          final batch = await Future.wait(
            assignments.skip(i).take(4).map((a) async {
              final json = await api.quest(s.accessToken, a.questId);
              return json == null
                  ? null
                  : (quest: questFromJson(json), assignment: a);
            }),
          );
          for (final entry in batch.nonNulls) {
            if (entry.quest.isDaily) {
              daily ??= entry;
            } else {
              regular ??= entry;
            }
          }
          if (daily != null && regular != null) break;
        }
        return [?regular, ?daily];
      });

  @override
  Future<List<QuestProgressEntry>> getProgress() =>
      guardQuestsRequest(sessionRepository, (s) async {
        final (assignments, catalog) = await (
          () async {
            final active = await _assignments(s.accessToken, 'IN_PROGRESS');
            final (ready, completed) = await (
              _assignments(s.accessToken, 'READY_TO_COMPLETE'),
              _assignments(s.accessToken, 'COMPLETED'),
            ).wait;
            return [...active, ...ready, ...completed];
          }(),
          api.catalog(s.accessToken),
        ).wait;
        final quests = {
          for (final json in catalog) (json['id'] as int): questFromJson(json),
        };
        final ids = assignments
            .map((a) => a.questId)
            .toSet()
            .where((id) => !quests.containsKey(id))
            .toList();
        for (var i = 0; i < ids.length; i += 4) {
          final batch = await Future.wait(
            ids.skip(i).take(4).map((id) => api.quest(s.accessToken, id)),
          );
          for (final json in batch.nonNulls) {
            quests[json['id'] as int] = questFromJson(json);
          }
        }
        return [
          for (final a in {for (final a in assignments) a.id: a}.values)
            (quest: quests[a.questId], assignment: a),
        ];
      });

  @override
  Future<QuestDetails> getDetails(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
  }) => guardQuestsRequest(sessionRepository, (s) async {
    final (assignment, activityData, savedData) = await (
      knownAssignment == null
          ? api
                .findAssignment(s.accessToken, quest.id, assignmentId)
                .then((json) => json == null ? null : assignmentFromJson(json))
          : Future.value(knownAssignment),
      api.activities(s.accessToken, quest.id),
      knownAssignment?.id != null || assignmentId != null
          ? api.savedActivities(
              s.accessToken,
              knownAssignment?.id ?? assignmentId!,
            )
          : Future<List<dynamic>?>.value(),
    ).wait;
    final rows = activityData.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));
    final saved = <int, Map<String, dynamic>>{};
    if (assignment != null) {
      final items =
          savedData ?? await api.savedActivities(s.accessToken, assignment.id);
      for (final item in items.cast<Map<String, dynamic>>()) {
        saved[item['activityId'] as int] = item;
      }
    }
    return (
      assignment: assignment,
      activities: rows
          .map((row) => activityFromJson(row, saved[row['id']]))
          .toList(),
    );
  });

  @override
  Future<QuestAssignment> start(int questId) => guardQuestsRequest(
    sessionRepository,
    (s) async => assignmentFromJson(await api.start(s.accessToken, questId)),
  );
  @override
  Future<QuestActivitySubmission> submit(
    int activityId,
    Map<String, Object> value,
  ) => guardQuestsRequest(sessionRepository, (s) async {
    final data = await api.submit(s.accessToken, activityId, value);
    final assignment = await api.assignment(
      s.accessToken,
      data['questUserId'] as int,
    );
    return (
      assignment: assignmentFromJson(assignment),
      isComplete: (data['progress'] as num) >= 100,
      response: data['responseText'] as String?,
    );
  });
  @override
  Future<void> finish(int assignmentId) => guardQuestsRequest(
    sessionRepository,
    (s) => api.complete(s.accessToken, assignmentId),
  );
}
