import '../domain/collaborative_quest.dart';
import '../domain/collaborative_quest_repository.dart';

class CollaborativeQuestUseCases {
  const CollaborativeQuestUseCases({required this.repository});
  final CollaborativeQuestRepository repository;
  Future<List<QuestInvitation>> invitations() => repository.invitations();
  Future<QuestParty> state(int questId, {int? sessionId}) =>
      repository.state(questId, sessionId: sessionId);
  Future<void> create(int questId) => repository.create(questId);
  Future<void> start(int sessionId) => repository.start(sessionId);
  Future<void> cancel(int sessionId) => repository.cancel(sessionId);
  Future<void> invite(int sessionId, int userId) =>
      repository.invite(sessionId, userId);
  Future<void> accept(int memberId) => repository.accept(memberId);
  Future<void> decline(int memberId) => repository.decline(memberId);
  Future<void> leave(int memberId) => repository.leave(memberId);
  Future<void> remove(int memberId) => repository.remove(memberId);
  Future<Map<int, QuestPerson>> people(Set<int> ids) => repository.people(ids);
  Future<List<QuestPerson>> friends() => repository.friends();
}
