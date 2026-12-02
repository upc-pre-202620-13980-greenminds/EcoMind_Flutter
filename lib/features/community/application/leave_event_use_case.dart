import '../domain/community_event_repository.dart';

class LeaveEventUseCase {
  const LeaveEventUseCase({required this.repository});
  final CommunityEventRepository repository;
  Future<void> execute(int eventId) => repository.leaveEvent(eventId);
}
