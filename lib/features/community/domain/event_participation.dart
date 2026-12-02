import 'community.dart';

class EventParticipation {
  const EventParticipation({
    required this.event,
    required this.communityName,
    required this.participantCount,
    required this.totalCapacity,
    required this.joined,
    required this.creator,
    required this.canCancelGroup,
    required this.chatAvailable,
    required this.chatExpiresAt,
    this.registrationId,
    this.familyId,
    this.creatorName = '',
  });

  final CommunityEvent event;
  final String communityName;
  final String creatorName;
  final int participantCount;
  final int totalCapacity;
  final bool joined;
  final bool creator;
  final bool canCancelGroup;
  final bool chatAvailable;
  final DateTime chatExpiresAt;
  final int? registrationId;
  final int? familyId;

  bool get active => DateTime.now().toUtc().isBefore(chatExpiresAt);
}

class NewCommunityEvent {
  const NewCommunityEvent({
    required this.communityId,
    required this.name,
    required this.description,
    required this.date,
    required this.startTime,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.capacity,
    this.imageUrl,
  });

  final int communityId;
  final String name;
  final String description;
  final String date;
  final String startTime;
  final String location;
  final double latitude;
  final double longitude;
  final int capacity;
  final String? imageUrl;
}
