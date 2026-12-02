import '../domain/community_event_repository.dart';

class RegisterForEventUseCase {
  const RegisterForEventUseCase({required this.repository});
  final CommunityEventRepository repository;
  Future<void> execute(int eventId, {int? familyId}) =>
      repository.registerForEvent(eventId, familyId: familyId);
}
