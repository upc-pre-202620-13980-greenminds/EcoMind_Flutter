import '../domain/community_event_repository.dart';

class DeleteCommunityEventUseCase {
  const DeleteCommunityEventUseCase({required this.repository});
  final CommunityEventRepository repository;
  Future<void> execute(int eventId) => repository.deleteEvent(eventId);
}
