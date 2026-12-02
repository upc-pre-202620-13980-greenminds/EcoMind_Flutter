import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../domain/collaborative_quest.dart';
import '../domain/collaborative_quest_repository.dart';
import 'quests_request_guard.dart';
import 'remote/collaborative_quest_api.dart';
import 'remote/quests_http_client.dart';

class CollaborativeQuestRepositoryImpl implements CollaborativeQuestRepository {
  CollaborativeQuestRepositoryImpl({
    required SessionRepository sessionRepository,
    CollaborativeQuestApi? api,
  }) : _sessions = sessionRepository,
       api = api ?? CollaborativeQuestApi(client: QuestsHttpClient());
  final CollaborativeQuestApi api;
  final SessionRepository _sessions;

  final _peopleCache =
      <int, ({int accountId, DateTime expires, Future<QuestPerson> person})>{};

  Future<dynamic> _request(
    String path, {
    String method = 'GET',
    Map<String, Object>? body,
    Map<String, String>? query,
  }) => guardQuestsRequest(
    _sessions,
    (s) => api.request(
      s.accessToken,
      path,
      method: method,
      body: body,
      query: query,
    ),
  );
  @override
  Future<List<QuestInvitation>> invitations() async =>
      (await _request('/collaborative-quest-members/me/invitations') as List)
          .map((e) => QuestInvitation.fromJson(e))
          .toList();

  @override
  Future<QuestParty> state(int questId, {int? sessionId}) async {
    final party = QuestParty.fromJson(
      await _request(
        sessionId == null
            ? '/collaborative-quests/state'
            : '/collaborative-quests/$sessionId/state',
        query: sessionId == null ? {'questId': '$questId'} : null,
      ),
    );
    if (sessionId != null || party.isEnrolled || party.sessionId == null) {
      return party;
    }
    // Like Android, prefer an accepted session over a newer pending invitation.
    final memberships = await _request(
      '/collaborative-quest-members/me',
      query: {'status': 'ACCEPTED'},
    ) as List;
    for (final member in memberships) {
      final enrolled = QuestParty.fromJson(
        await _request('/collaborative-quests/${member['sessionId']}/state'),
      );
      if (enrolled.questId == questId &&
          const ['PENDING', 'STARTED'].contains(enrolled.status)) {
        return enrolled;
      }
    }
    return party;
  }

  @override
  Future<void> create(int questId) async {
    await _request(
      '/collaborative-quests',
      method: 'POST',
      body: {'questId': questId},
    );
  }

  @override
  Future<void> start(int sessionId) async {
    await _request('/collaborative-quests/$sessionId/start', method: 'POST');
  }

  @override
  Future<void> cancel(int sessionId) async {
    await _request('/collaborative-quests/$sessionId', method: 'DELETE');
  }

  @override
  Future<void> invite(int sessionId, int userId) async {
    await _request(
      '/collaborative-quest-members',
      method: 'POST',
      body: {'sessionId': sessionId, 'invitedUserId': userId},
    );
  }

  @override
  Future<void> accept(int memberId) => _memberAction(memberId, 'accept');
  @override
  Future<void> decline(int memberId) => _memberAction(memberId, 'decline');
  @override
  Future<void> leave(int memberId) => _memberAction(memberId, 'leave');
  @override
  Future<void> remove(int memberId) => _memberAction(memberId, 'remove');
  Future<void> _memberAction(int memberId, String action) async {
    await _request(
      '/collaborative-quest-members/$memberId/$action',
      method: 'PATCH',
    );
  }

  @override
  Future<Map<int, QuestPerson>> people(Set<int> ids) async {
    if (ids.isEmpty) return {};
    final accountId = (await _sessions.getSession())?.accountId;
    final people = await Future.wait(
      ids.map((id) async {
        final cached = _peopleCache[id];
        if (cached != null &&
            cached.accountId == accountId &&
            DateTime.now().isBefore(cached.expires)) {
          return cached.person;
        }
        final person = _person(id);
        if (accountId != null) {
          _peopleCache[id] = (
            accountId: accountId,
            expires: DateTime.now().add(const Duration(minutes: 5)),
            person: person,
          );
        }
        return person;
      }),
    );
    return {for (final person in people) person.id: person};
  }

  Future<QuestPerson> _person(int id) async {
    try {
      final data = await _request('/user/$id') as Map<String, dynamic>;
      return QuestPerson(
        id,
        name: data['name'] as String?,
        avatar: data['avatarImageReference'] as String?,
      );
    } catch (_) {
      _peopleCache.remove(id);
      return QuestPerson(id);
    }
  }

  @override
  Future<List<QuestPerson>> friends() async {
    final session = await _sessions.getSession();
    final userId = session?.accountId;
    final rows =
        await _request('/friend', query: {'user_id': '$userId'}) as List;
    final ids = <int>{
      for (final row in rows)
        if (row['status'] == 'ACCEPTED' &&
            (row['requesterId'] == userId || row['receiverId'] == userId))
          (row['requesterId'] == userId
                  ? row['receiverId']
                  : row['requesterId'])
              as int,
    };
    return (await people(ids)).values.toList()..sort(
      (a, b) =>
          (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()),
    );
  }
}
