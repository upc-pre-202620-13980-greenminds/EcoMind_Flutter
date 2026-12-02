import 'dart:convert';
import 'dart:io';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/gamification/domain/ranking.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quest_api.dart';
import 'package:ecomind_parents/features/quests/infrastructure/remote/quests_http_client.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/family_api.dart';
import 'package:http/http.dart' as http;

class RankingRepository {
  RankingRepository({
    required this.sessions,
    QuestApi? quests,
    required this.families,
    this._clock = DateTime.now,
  }) : quests = quests ?? QuestApi(client: QuestsHttpClient());

  static const _pageSize = 100;
  static const _topSize = 20;
  static const _sessionExpired = ApiException(
    statusCode: HttpStatus.unauthorized,
    code: 'UNAUTHORIZED',
    message: '',
  );

  final SessionRepository sessions;
  final QuestApi quests;
  final FamilyApi families;
  final DateTime Function() _clock;

  Future<bool> _hasRecentCompletedActivity(
    Session session,
    DateTime now,
  ) async {
    final date = now.toLocal();
    final firstDay = DateTime(date.year, date.month, date.day - 6);
    final today = DateTime(date.year, date.month, date.day);
    // Activity dates can already show tomorrow when the server has crossed UTC midnight.
    final utc = now.toUtc();
    final serverDay = DateTime(utc.year, utc.month, utc.day);
    final lastDay = serverDay.isAfter(today) ? serverDay : today;
    // Quest dates use Lima time and can be one day earlier than the activity date.
    final oldestQuestDay = DateTime(date.year, date.month, date.day - 7);
    const statuses = [
      'IN_PROGRESS',
      'READY_TO_COMPLETE',
      'COMPLETED',
      'EXPIRED',
      'CANCELLED',
    ];
    final assignByStatus = await Future.wait(
      statuses.map((status) => quests.assignments(session.accessToken, status)),
    );
    final assignmentIds = <int>{};
    for (final raw in assignByStatus.expand((entries) => entries)) {
      final assignment = raw as Map<String, dynamic>;
      final end = DateTime.tryParse(assignment['endDate'] as String? ?? '');
      if (assignment['status'] == 'COMPLETED' &&
          end != null &&
          DateTime(end.year, end.month, end.day).isBefore(oldestQuestDay)) {
        continue;
      }
      assignmentIds.add((assignment['id'] as num).toInt());
    }
    final ids = assignmentIds.toList();
    const batchSize = 4;
    for (var offset = 0; offset < ids.length; offset += batchSize) {
      final results = await Future.wait(
        ids.skip(offset).take(batchSize).map((id) async {
          final activities = await quests.savedActivities(
            session.accessToken,
            id,
          );
          return activities.cast<Map<String, dynamic>>().any((activity) {
            final end = DateTime.tryParse(activity['endDate'] as String? ?? '');
            if ((activity['progress'] as num? ?? 0) < 100 || end == null) {
              return false;
            }
            final completed = DateTime(end.year, end.month, end.day);
            return !completed.isBefore(firstDay) && !completed.isAfter(lastDay);
          });
        }),
      );
      if (results.contains(true)) return true;
    }
    return false;
  }

  Future<Ranking> load(RankingType type, RankingPeriod period) async {
    final session = await sessions.getSession();
    final now = _clock();
    if (session == null || session.isExpired(now)) {
      throw _sessionExpired;
    }

    final hasActivity = await _hasRecentCompletedActivity(session, now);
    if (!hasActivity) {
      await _checkSession(session);
      return const Ranking.locked();
    }

    final start = period.start(now);
    final path = '/api/v1/gamification/rankings/${type.name.toUpperCase()}';
    late Map<int, ({String name, int total})> participants;
    Map<int, int>? scores;
    int? currentId;
    await Future.wait<void>([
      _readParticipants(session, path).then((value) => participants = value),
      if (start != null)
        _readScores(session, path, start, now).then((value) => scores = value),
      _currentParticipant(session, type).then((value) => currentId = value),
    ]);
    await _checkSession(session);
    if (type == RankingType.local && participants.isEmpty) {
      return const Ranking.noLocality();
    }
    final points = scores;
    final standing = [
      for (final participant in participants.entries)
        (
          id: participant.key,
          name: participant.value.name,
          points: points == null
              ? participant.value.total
              : points[participant.key] ?? 0,
        ),
    ]..removeWhere((participant) => participant.points <= 0);
    standing.sort((left, right) {
      final pointsOrder = right.points.compareTo(left.points);
      if (pointsOrder != 0) return pointsOrder;
      final nameOrder = left.name.compareTo(right.name);
      return nameOrder != 0 ? nameOrder : left.id.compareTo(right.id);
    });

    final entries = <RankingEntry>[];
    RankingEntry? current;
    for (var index = 0; index < standing.length; index++) {
      final participant = standing[index];
      final isCurrent = participant.id == currentId;
      if (index >= _topSize && !isCurrent) continue;
      final entry = RankingEntry(
        position: index + 1,
        name: participant.name,
        ecopoints: participant.points,
        isCurrent: isCurrent,
      );
      if (index < _topSize) entries.add(entry);
      if (isCurrent) current = entry;
    }
    return Ranking(entries: entries, currentEntry: current);
  }

  Future<int?> _currentParticipant(Session session, RankingType type) async {
    if (type != RankingType.families) return session.accountId;
    final memberships = await families.getMemberships(
      session.accessToken,
      userId: session.accountId,
    );
    return memberships.isEmpty ? null : memberships.first.familyId;
  }

  Future<Map<int, ({String name, int total})>> _readParticipants(
    Session session,
    String path,
  ) async {
    final participants = <int, ({String name, int total})>{};
    await for (final item in _readPages(session, '$path/participants')) {
      participants[item['beneficiaryId'] as int] = (
        name: item['displayName'] as String,
        total: item['totalEcopoints'] as int,
      );
    }
    return participants;
  }

  Future<Map<int, int>> _readScores(
    Session session,
    String path,
    DateTime start,
    DateTime now,
  ) async {
    final end = now.toUtc();
    if (!start.isBefore(end)) return {};
    final points = <int, int>{};
    final transactionIds = <String>{};
    await for (final item in _readPages(session, '$path/transactions', {
      'from': start.toUtc().toIso8601String(),
      'to': end.toIso8601String(),
    })) {
      if (!transactionIds.add(item['id'] as String)) continue;
      final id = item['beneficiaryId'] as int;
      points[id] = (points[id] ?? 0) + (item['ecopoints'] as int);
    }
    return points;
  }

  Stream<Map<String, dynamic>> _readPages(
    Session session,
    String path, [
    Map<String, String> filters = const {},
  ]) async* {
    var page = 0;
    while (true) {
      final response = await http
          .get(
            ApiConfig.uri(path, {
              ...filters,
              'page': '$page',
              'size': '$_pageSize',
            }),
            headers: {'Authorization': 'Bearer ${session.accessToken}'},
          )
          .timeout(ApiConfig.timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw ApiException.fromResponse(response);
      }

      final result =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final items = (result['items'] as List).cast<Map<String, dynamic>>();
      final hasNext = result['hasNext'] as bool;
      if (result['page'] != page || (hasNext && items.isEmpty)) {
        throw const FormatException('Invalid ranking page');
      }
      for (final item in items) {
        yield item;
      }
      if (!hasNext) break;
      await _checkSession(session);
      page++;
    }
  }

  Future<void> _checkSession(Session initial) async {
    final current = await sessions.getSession();
    if (current == null ||
        current.accountId != initial.accountId ||
        current.accessToken != initial.accessToken ||
        current.isExpired(_clock())) {
      throw _sessionExpired;
    }
  }
}
