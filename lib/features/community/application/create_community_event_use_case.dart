import '../domain/community_event_repository.dart';
import '../domain/community.dart';
import '../domain/event_participation.dart';

class CreateCommunityEventUseCase {
  const CreateCommunityEventUseCase({required this.repository});
  final CommunityEventRepository repository;
  Future<CommunityEvent> execute(NewCommunityEvent event) =>
      repository.createEvent(event);
}
