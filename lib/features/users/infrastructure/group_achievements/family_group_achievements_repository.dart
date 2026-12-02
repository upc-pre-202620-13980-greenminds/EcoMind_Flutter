import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../../domain/family_repository.dart';
import '../../domain/group_achievements/group_achievement.dart';
import '../../domain/group_achievements/group_achievements_repository.dart';
import '../users_request_guard.dart';
import 'family_group_achievements_api.dart';

class FamilyGroupAchievementsRepository implements GroupAchievementsRepository {
  const FamilyGroupAchievementsRepository({
    required this.families,
    required this.sessions,
    required this.api,
  });

  final FamilyRepository families;
  final SessionRepository sessions;
  final FamilyGroupAchievementsApi api;

  @override
  Future<List<AchievementGroup>> getMyGroups() async {
    final family = await families.getMyFamily();
    if (family == null) return const [];
    return [
      AchievementGroup(
        key: (type: AchievementGroupType.family, id: family.id),
        name: family.name,
      ),
    ];
  }

  @override
  Future<List<GroupAchievement>> getAchievements(AchievementGroupKey group) {
    if (group.type != AchievementGroupType.family) {
      throw UnsupportedError('The family repository only reads family awards.');
    }

    return guardUsersRequest(sessions, (session) async {
      final awards = await api.getAwards(session.accessToken, group.id);
      final catalog = await api.getCatalog(session.accessToken);
      final definitions = {
        for (final definition in catalog)
          if (definition.scope == FamilyGroupAchievementsApi.scope)
            definition.id: definition,
      };
      final awardedIds = awards.map((award) => award.achievementId).toSet();

      return [
        for (final award in awards)
          GroupAchievement(
            name: definitions[award.achievementId]?.name,
            awardedAt: DateTime.parse(award.awardedAt),
          ),
        for (final definition in definitions.values)
          if (definition.active && !awardedIds.contains(definition.id))
            GroupAchievement(
              name: definition.name,
              description: definition.description,
            ),
      ];
    });
  }
}
