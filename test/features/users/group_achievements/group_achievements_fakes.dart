import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/domain/group_achievements/group_achievement.dart';
import 'package:ecomind_parents/features/users/domain/group_achievements/group_achievements_repository.dart';

const familyGroup = AchievementGroup(
  key: (type: AchievementGroupType.family, id: 7),
  name: 'Familia de prueba',
);
const communityGroup = AchievementGroup(
  key: (type: AchievementGroupType.community, id: 7),
  name: 'Comunidad de prueba',
);
const otherCommunity = AchievementGroup(
  key: (type: AchievementGroupType.community, id: 8),
  name: 'Otra comunidad de prueba',
);

class TestSessions implements SessionRepository {
  Session? session = Session(
    accessToken: 'test-token',
    accountId: 1,
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  );

  @override
  Future<Session?> getSession() async => session;

  @override
  Future<void> saveSession(Session session) async => this.session = session;

  @override
  Future<void> clearSession() async => session = null;
}

class TestGroupAchievementsRepository implements GroupAchievementsRepository {
  List<AchievementGroup> groups = [familyGroup];
  late Future<List<GroupAchievement>> Function(AchievementGroupKey) load;

  @override
  Future<List<AchievementGroup>> getMyGroups() async => groups;

  @override
  Future<List<GroupAchievement>> getAchievements(AchievementGroupKey group) =>
      load(group);
}
