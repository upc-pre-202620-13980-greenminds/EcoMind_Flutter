import 'package:ecomind_parents/core/api_config.dart';
import 'package:ecomind_parents/core/async_cache.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../domain/family_plan.dart';
import '../domain/family_plan_repository.dart';
import '../domain/quest.dart';
import '../domain/quest_repository.dart';
import '../domain/quest_exception.dart';
import 'quests_request_guard.dart';
import 'remote/family_plan_api.dart';
import 'remote/quests_http_client.dart';

class FamilyPlanRepositoryImpl implements FamilyPlanRepository {
  FamilyPlanRepositoryImpl({
    required this._sessions,
    required this._quests,
    FamilyPlanApi? api,
  }) : api = api ?? FamilyPlanApi(client: QuestsHttpClient());
  final FamilyPlanApi api;
  final SessionRepository _sessions;
  final QuestRepository _quests;
  final _questCache = <int, Quest>{};
  final _views = AsyncCache();
  final _reads = AsyncCache();
  static const _viewLifetime = Duration(seconds: 15);
  @override
  void invalidateViews() => _views.clear();

  @override
  Future<FamilyPlanDetails?> previousDetails(int planId) async =>
      _views.peek<FamilyPlanDetails>((
        await _accountId(),
        'details',
        planId,
      ), allowExpired: true);
  @override
  Future<FamilyPlanOverview?> previousOverview() async =>
      _views.peek<FamilyPlanOverview>((
        await _accountId(),
        'overview',
      ), allowExpired: true);

  Future<int> _accountId() async {
    final session = await _sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw const QuestException(QuestError.sessionExpired);
    }
    return session.accountId;
  }

  @override
  Future<FamilyPlanOverview> loadOverview({bool refresh = false}) async {
    final account = await _accountId();
    if (refresh) _views.clear();
    return _views.read(
      (account, 'overview'),
      overview,
      lifetime: _viewLifetime,
    );
  }

  @override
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

  @override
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

  @override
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
      throw const QuestException(QuestError.sessionExpired);
    }
    Future<dynamic> send() => guardQuestsRequest(
      _sessions,
      (s) => api.request(
        s.accessToken,
        path,
        method: method,
        body: body,
        query: query,
        allowNotFound: allowNotFound,
      ),
    );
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

  @override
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

  @override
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

  @override
  Future<FamilyPlan?> active(int familyId) async {
    final json = await _request(
      '/family-plans/active',
      query: {'familyId': '$familyId'},
      allowNotFound: true,
    );
    return json == null ? null : FamilyPlan.fromJson(json);
  }

  @override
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
          } on QuestException catch (error) {
            if (error.error != QuestError.notFound) rethrow;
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

  @override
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

  @override
  Future<List<Quest>> search(String title) async {
    final quests = await _quests.searchFamily(title.trim());
    _questCache.addAll({for (final quest in quests) quest.id: quest});
    return quests;
  }

  @override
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

  @override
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

  @override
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

  @override
  Future<void> delete(int planId) async {
    if (!(await details(planId)).canDelete) throw const FamilyPlanRule('owner');
    await _request('/family-plans/$planId', method: 'DELETE');
  }

  @override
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

  @override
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
