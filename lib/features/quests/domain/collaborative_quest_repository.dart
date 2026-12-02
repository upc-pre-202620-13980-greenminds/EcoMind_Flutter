import 'collaborative_quest.dart';

abstract class CollaborativeQuestRepository {
  Future<List<QuestInvitation>> invitations();
  Future<QuestParty> state(int questId, {int? sessionId});
  Future<void> create(int questId);
  Future<void> start(int sessionId);
  Future<void> cancel(int sessionId);
  Future<void> invite(int sessionId, int userId);
  Future<void> accept(int memberId);
  Future<void> decline(int memberId);
  Future<void> leave(int memberId);
  Future<void> remove(int memberId);
  Future<Map<int, QuestPerson>> people(Set<int> ids);
  Future<List<QuestPerson>> friends();
}
