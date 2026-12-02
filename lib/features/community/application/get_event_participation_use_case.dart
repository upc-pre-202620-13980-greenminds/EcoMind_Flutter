import '../domain/community_event_repository.dart';
import '../domain/event_participation.dart';

class GetEventParticipationUseCase {
  const GetEventParticipationUseCase({required this.repository});
  final CommunityEventRepository repository;
  Future<List<EventParticipation>> execute({int? communityId}) =>
      repository.getEventParticipation(communityId: communityId);
}
