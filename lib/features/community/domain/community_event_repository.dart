import 'community.dart';
import 'community_icon.dart';
import 'event_participation.dart';

abstract interface class CommunityEventRepository {
  Future<bool> canCreateEvents();
  Future<String> uploadEventImage(CommunityIcon image);
  Future<CommunityEvent> createEvent(NewCommunityEvent event);
  Future<List<EventParticipation>> getEventParticipation({int? communityId});
  Future<void> registerForEvent(int eventId, {int? familyId});
  Future<void> leaveEvent(int eventId);
  Future<void> cancelEventGroup(int eventId, int registrationId);
  Future<void> deleteEvent(int eventId);
}
