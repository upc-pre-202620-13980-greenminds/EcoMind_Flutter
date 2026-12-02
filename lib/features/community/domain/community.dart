class Community {
  const Community({
    required this.id,
    required this.name,
    required this.description,
    required this.locality,
    this.iconUrl,
    this.type = 'LOCAL',
    this.topic,
    this.memberLimit,
    this.createdBy,
  });

  final int id;
  final String name;
  final String description;
  final String locality;
  final String? iconUrl;
  final String type;
  final String? topic;
  final int? memberLimit;
  final int? createdBy;

  bool get isTopic => type.toUpperCase() == 'TOPIC';
}

class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.availablePlaces,
    this.imageUrl,
    this.date,
    this.startTime,
  });

  final int id;
  final String name;
  final String description;
  final String location;
  final int availablePlaces;
  final String? imageUrl;
  final String? date;
  final String? startTime;
}

class CommunityGoal {
  const CommunityGoal({
    required this.id,
    required this.communityId,
    required this.topic,
    required this.title,
    required this.progress,
    required this.target,
    required this.participants,
    required this.status,
  });

  final int id;
  final int communityId;
  final String topic;
  final String title;
  final int progress;
  final int target;
  final int participants;
  final String status;

  bool get isActive => status.toLowerCase() == 'active';

  double get fraction =>
      target <= 0 ? 0 : (progress / target).clamp(0.0, 1.0).toDouble();
}

typedef CommunityDirectory = ({
  List<Community> communities,
  Set<int> membershipIds,
});
