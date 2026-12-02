import 'package:ecomind_parents/features/community/infrastructure/community_repository.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../../domain/group_achievements/group_achievement.dart';
import '../../domain/group_achievements/group_achievements_repository.dart';
import '../remote/achievement_award_dto.dart';
import '../remote/gamification_api.dart';
import '../users_request_guard.dart';

class GroupAchievementsRepositoryImpl implements GroupAchievementsRepository {
  const GroupAchievementsRepositoryImpl({
    required this.family,
    required this.communities,
    required this.sessions,
    required this.api,
  });

  final GroupAchievementsRepository family;
  final CommunityRepository communities;
  final SessionRepository sessions;
  final GamificationApi api;

  @override
  Future<List<AchievementGroup>> getMyGroups() =>
      guardUsersRequest(sessions, (_) async {
        final families = await family.getMyGroups();
        final memberships = await communities.getMyCommunities();
        return [
          ...families,
          for (final community in memberships)
            AchievementGroup(
              key: (type: AchievementGroupType.community, id: community.id),
              name: community.name,
            ),
        ];
      });

  @override
  Future<List<GroupAchievement>> getAchievements(AchievementGroupKey group) {
    if (group.type == AchievementGroupType.family) {
      return family.getAchievements(group);
    }
    return guardUsersRequest(sessions, (session) async {
      final token = session.accessToken;
      final awards = <String, AchievementAwardDto>{};
      final seenAwards = <String>{};
      for (var page = 0; ; page++) {
        final rows = await api.getCommunityAchievements(
          token,
          group.id,
          page: page,
        );
        final before = seenAwards.length;
        for (final row in rows) {
          seenAwards.add(row.id);
          if (row.scope != 'COMMUNITY' || row.communityId != group.id) {
            throw const FormatException('Unexpected community award');
          }
          final achievementId = row.achievementId;
          if (achievementId != null) {
            awards.putIfAbsent(achievementId, () => row);
          }
        }
        if (rows.length < GamificationApi.pageSize ||
            seenAwards.length == before) {
          break;
        }
      }
      if (awards.isEmpty) return const [];

      final names = <String, String>{};
      final seenDefinitions = <String>{};
      for (var page = 0; names.length < awards.length; page++) {
        final definitions = await api.getAchievementCatalog(
          token,
          page: page,
          scope: 'COMMUNITY',
        );
        final before = seenDefinitions.length;
        for (final definition in definitions) {
          seenDefinitions.add(definition.id);
          if (awards.containsKey(definition.id)) {
            names[definition.id] = definition.name;
          }
        }
        if (definitions.length < GamificationApi.pageSize ||
            seenDefinitions.length == before) {
          break;
        }
      }
      return [
        for (final entry in awards.entries)
          GroupAchievement(
            name: names[entry.key],
            awardedAt: DateTime.parse(entry.value.awardedAt),
          ),
      ];
    });
  }
}
