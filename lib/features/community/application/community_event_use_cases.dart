import '../domain/community.dart';
import '../domain/community_event_repository.dart';
import '../domain/community_icon.dart';
import '../domain/event_participation.dart';

class CommunityEventUseCases {
  const CommunityEventUseCases(this.repository);

  final CommunityEventRepository repository;

  Future<bool> canCreate() => repository.canCreateEvents();
  Future<String> uploadImage(CommunityIcon image) =>
      repository.uploadEventImage(image);
  Future<CommunityEvent> create(NewCommunityEvent event) =>
      repository.createEvent(event);
  Future<List<EventParticipation>> list({int? communityId}) =>
      repository.getEventParticipation(communityId: communityId);
}
