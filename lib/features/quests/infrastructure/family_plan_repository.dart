import 'dart:convert';

import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/core/async_cache.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository.dart';
import 'package:http/http.dart' as http;

class FamilyPlanRepository {
  FamilyPlanRepository({required this._sessions, required this._quests});
  final SessionRepository _sessions;
  final QuestRepository _quests;
  final _questCache = <int, Quest>{};
  final _views = AsyncCache();
  final _reads = AsyncCache();
  static const _viewLifetime = Duration(seconds: 15);
  void invalidateViews() => _views.clear();

  Future<FamilyPlanDetails?> previousDetails(int planId) async =>
      _views.peek<FamilyPlanDetails>((
        await _accountId(),
        'details',
        planId,
      ), allowExpired: true);
  Future<FamilyPlanOverview?> previousOverview() async =>
      _views.peek<FamilyPlanOverview>((
        await _accountId(),
        'overview',
      ), allowExpired: true);

  Future<int> _accountId() async {
    final session = await _sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw const ApiException(
        statusCode: 401,
        code: 'UNAUTHORIZED',
        message: '',
      );
    }
    return session.accountId;
  }

  Future<FamilyPlanOverview> loadOverview({bool refresh = false}) async {
    final account = await _accountId();
    if (refresh) _views.clear();
    return _views.read(
      (account, 'overview'),
      overview,
      lifetime: _viewLifetime,
    );
  }

  Future<FamilyPlanDetails> loadDetails(
    int planId, {
    bool refresh = false,
  }) async {
    final account = await _accountId();
    if (refresh) _views.clear();
    return _views.read(
      (account, 'details', planId),
      () => details(planId),
      lifetime: _viewLifetime,
    );
  }

  Future<FamilyPlanExecution> loadExecution(
    int planId,
    int itemId, {
    bool refresh = false,
  }) async {
    final account = await _accountId();
    if (refresh) invalidateViews();
    return _views.read(
      (account, 'execution', planId, itemId),
      () => execution(planId, itemId),
      lifetime: _viewLifetime,
    );
  }

  void rememberDetails(FamilyPlanDetails details) {
    _views.put(
      (details.membership.userId, 'details', details.plan.id),
      details,
      lifetime: _viewLifetime,
    );
  }

  Future<dynamic> _request(
    String path, {
    String method = 'GET',
    Map<String, Object>? body,
    Map<String, String>? query,
    bool allowNotFound = false,
  }) async {
    if (method != 'GET') invalidateViews();
    final session = await _sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw const ApiException(
        statusCode: 401,
        code: 'UNAUTHORIZED',
        message: '',
      );
    }
    Future<dynamic> send() async {
      final client = http.Client();
      try {
        final request = http.Request(
          method,
          ApiConfig.uri('/api/v1$path', query),
        )..headers['Authorization'] = 'Bearer ${session.accessToken}';
        if (body != null) {
          request.headers['Content-Type'] = 'application/json';
          request.body = jsonEncode(body);
        }
        final response = await client
            .send(request)
            .then(http.Response.fromStream)
            .timeout(ApiConfig.timeout);
        if (allowNotFound && response.statusCode == 404) return null;
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw ApiException.fromResponse(response);
        }
        return response.bodyBytes.isEmpty
            ? null
            : jsonDecode(utf8.decode(response.bodyBytes));
      } finally {
        client.close();
      }
    }

    if (method != 'GET') {
      _reads.clear();
      try {
        return await send();
      } finally {
        _reads.clear();
        if (path.endsWith('/activate') ||
            path.endsWith('/complete') ||
            method == 'DELETE') {
          _quests.invalidateProgress();
        }
      }
    }
    return _reads.read((
      session.accountId,
      ApiConfig.uri('/api/v1$path', query).toString(),
      allowNotFound,
    ), send);
  }

  Future<PlanMembership?> membership() async {
    final userId = (await _sessions.getSession())?.accountId;
    final rows =
        await _request('/family_user', query: {'user_id': '$userId'}) as List;
    final row = rows.where((r) => r['userId'] == userId).firstOrNull;
    return row == null
        ? null
        : PlanMembership(
            familyId: row['familyId'] as int,
            userId: userId!,
            role: row['familyRole'] as String,
          );
  }

  Future<FamilyPlanOverview> overview() async {
    final member = await membership();
    if (member == null) return const FamilyPlanOverview();
    final rows = await _request(
      '/family-plans',
      query: {'familyId': '${member.familyId}'},
    ) as List;
    final plans = rows.map((e) => FamilyPlan.fromJson(e)).toList()
      ..sort((a, b) => b.id.compareTo(a.id));
    return FamilyPlanOverview(membership: member, plans: plans);
  }

  Future<FamilyPlan?> active(int familyId) async {
    final json = await _request(
      '/family-plans/active',
      query: {'familyId': '$familyId'},
      allowNotFound: true,
    );
    return json == null ? null : FamilyPlan.fromJson(json);
  }

  Future<FamilyPlanDetails> details(int planId) async {
    final (member, json) = await (
      membership(),
      _request('/family-plans/$planId'),
    ).wait;
    final plan = FamilyPlan.fromJson(json);
    if (member == null || member.familyId != plan.familyId) {
      throw const FamilyPlanRule('membership');
    }
    final ids = plan.items
        .map((i) => i.questId)
        .toSet()
        .where((id) => !_questCache.containsKey(id))
        .toList();
    for (var index = 0; index < ids.length; index += 4) {
      await Future.wait(
        ids.skip(index).take(4).map((id) async {
          try {
            _questCache[id] = await _quests.getQuest(id);
          } on ApiException catch (error) {
            if (error.statusCode != 404) rethrow;
          }
        }),
      );
    }
    return FamilyPlanDetails(
      plan: plan,
      membership: member,
      quests: {
        for (final item in plan.items) item.questId: ?_questCache[item.questId],
      },
    );
  }

  Future<FamilyPlan> ensureDraft() async {
    final current = await loadOverview();
    if (current.membership == null) throw const FamilyPlanRule('membership');
    if (!current.membership!.isParent) throw const FamilyPlanRule('parent');
    return current.draft ??
        FamilyPlan.fromJson(
          await _request(
            '/family-plans',
            method: 'POST',
            body: {
              'familyId': current.membership!.familyId,
              'items': <Object>[],
            },
          ),
        );
  }

  Future<List<Quest>> search(String title) async {
    final quests = await _quests.searchFamily(title.trim());
    _questCache.addAll({for (final quest in quests) quest.id: quest});
    return quests;
  }

  Future<FamilyPlan> update(
    int planId,
    List<int> questIds, {
    FamilyPlanDetails? knownDraft,
  }) async {
    final draft = knownDraft ?? await details(planId);
    if (draft.plan.id != planId || !draft.canEdit) {
      throw const FamilyPlanRule('owner');
    }
    // PUT checks ownership and draft status again on the server.
    final updated = FamilyPlan.fromJson(
      await _request(
        '/family-plans/$planId',
        method: 'PUT',
        body: {
          'items': [
            for (final id in questIds.toSet()) {'questId': id},
          ],
        },
      ),
    );
    rememberDetails(
      FamilyPlanDetails(
        plan: updated,
        membership: draft.membership,
        quests: {...draft.quests, ..._questCache},
      ),
    );
    return updated;
  }

  Future<FamilyPlan> activate(int planId) async {
    final current = await details(planId);
    if (!current.canActivate) {
      throw const FamilyPlanRule('selection');
    }
    final plan = FamilyPlan.fromJson(
      await _request('/family-plans/$planId/activate', method: 'POST'),
    );
    rememberDetails(
      FamilyPlanDetails(
        plan: plan,
        membership: current.membership,
        quests: current.quests,
      ),
    );
    return plan;
  }

  Future<FamilyPlan> complete(int planId) async {
    final current = await details(planId);
    if (!current.canComplete) {
      throw const FamilyPlanRule('progress');
    }
    final plan = FamilyPlan.fromJson(
      await _request('/family-plans/$planId/complete', method: 'POST'),
    );
    rememberDetails(
      FamilyPlanDetails(
        plan: plan,
        membership: current.membership,
        quests: current.quests,
      ),
    );
    return plan;
  }

  Future<void> delete(int planId) async {
    if (!(await details(planId)).canDelete) throw const FamilyPlanRule('owner');
    await _request('/family-plans/$planId', method: 'DELETE');
  }

  Future<FamilyPlanExecution> execution(
    int planId,
    int itemId, {
    QuestAssignment? knownAssignment,
  }) async {
    final current = await details(planId);
    final item = current.plan.items.singleWhere((i) => i.id == itemId);
    final quest = current.quests[item.questId];
    if (item.sessionId == null || quest == null || quest.type != 'FAMILY') {
      throw const FamilyPlanRule('unavailable');
    }
    final assignment =
        knownAssignment ??
        await _quests.familyAssignment(item.questId, item.sessionId!);
    final activities = await _quests.getDetails(
      quest,
      knownAssignment: assignment,
      expectedSessionId: item.sessionId,
    );
    if (activities.activities.any((a) => a.type != 'CHECKBOX')) {
      throw const FamilyPlanRule('unsupported');
    }
    final result = FamilyPlanExecution(
      details: current,
      item: item,
      quest: quest,
      activities: activities,
    );
    rememberDetails(current);
    _views.put(
      (current.membership.userId, 'execution', planId, itemId),
      result,
      lifetime: _viewLifetime,
    );
    return result;
  }

  Future<FamilyPlanExecution> check(
    int planId,
    int itemId,
    int activityId,
    bool checked, {
    FamilyPlanExecution? knownExecution,
  }) async {
    final current = knownExecution ?? await execution(planId, itemId);
    if (current.details.plan.id != planId || current.item.id != itemId) {
      throw const FamilyPlanRule('unavailable');
    }
    if (!current.canCheck) throw const FamilyPlanRule('inactive');
    if (!current.activities.activities.any(
      (a) => a.assignmentId == activityId && a.type == 'CHECKBOX',
    )) {
      throw const FamilyPlanRule('unavailable');
    }
    final saved = await _quests.submit(activityId, {'checked': checked});
    invalidateViews();
    return execution(planId, itemId, knownAssignment: saved.assignment);
  }
}

class FamilyPlanRule implements Exception {
  const FamilyPlanRule(this.reason);
  final String reason;
}
