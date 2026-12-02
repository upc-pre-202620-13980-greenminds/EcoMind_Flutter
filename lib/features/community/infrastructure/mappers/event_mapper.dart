import '../../domain/community.dart';
import '../../domain/event_participation.dart';

CommunityEvent eventFromJson(Map<String, dynamic> json) => CommunityEvent(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  location: json['location'] as String? ?? '',
  availablePlaces: (json['capacity'] as num).toInt(),
  imageUrl: json['image_url'] as String?,
  date: json['date'] as String?,
  startTime: json['start_time'] as String?,
);

EventParticipation participationFromJson(Map<String, dynamic> json) =>
    EventParticipation(
      event: eventFromJson(json['event'] as Map<String, dynamic>),
      communityName: json['community_name'] as String,
      creatorName: json['creator_name'] as String? ?? '',
      participantCount: (json['participant_count'] as num).toInt(),
      totalCapacity: (json['total_capacity'] as num).toInt(),
      joined: json['joined'] as bool,
      creator: json['creator'] as bool,
      canCancelGroup: json['can_cancel_group'] as bool,
      chatAvailable: json['chat_available'] as bool,
      chatExpiresAt: DateTime.parse(json['chat_expires_at'] as String).toUtc(),
      registrationId: (json['registration_id'] as num?)?.toInt(),
      familyId: (json['family_id'] as num?)?.toInt(),
    );
