import 'package:ecomind_parents/features/community/domain/community.dart';

typedef AchievementShareRequest = ({
  String requestId,
  String awardId,
  int communityId,
});

class AchievementShare {
  const AchievementShare({
    required this.request,
    required this.status,
    this.publicationId,
  });

  final AchievementShareRequest request;
  final String status;
  final int? publicationId;

  bool get isPublished => status == 'PUBLISHED' && publicationId != null;
}

typedef AchievementShareOptions = ({
  List<Community> communities,
  AchievementShareRequest? draft,
  AchievementShare? share,
});

abstract class AchievementShareRepository {
  Future<AchievementShareOptions> load(String awardId);
  Future<AchievementShare> submit(String awardId, int communityId);
}
