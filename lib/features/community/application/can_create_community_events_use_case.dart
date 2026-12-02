import '../domain/community_event_repository.dart';

class CanCreateCommunityEventsUseCase {
  const CanCreateCommunityEventsUseCase({required this.repository});
  final CommunityEventRepository repository;
  Future<bool> execute() => repository.canCreateEvents();
}
