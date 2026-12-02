import '../domain/community_event_repository.dart';

class CancelEventGroupUseCase {
  const CancelEventGroupUseCase({required this.repository});
  final CommunityEventRepository repository;
  Future<void> execute(int eventId, int registrationId) =>
      repository.cancelEventGroup(eventId, registrationId);
}
