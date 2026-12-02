import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/achievement_repository.dart';
import 'package:ecomind_parents/features/users/domain/my_achievement.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/achievement_award_dto.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/achievement_dto.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/gamification_api.dart';
import 'package:ecomind_parents/features/users/infrastructure/users_request_guard.dart';

class AchievementRepositoryImpl implements AchievementRepository {
  static const _individualScope = 'INDIVIDUAL';

  final GamificationApi gamificationApi;
  final SessionRepository sessionRepository;

  const new({required this.gamificationApi, required this.sessionRepository});

  @override
  Future<List<MyAchievement>> getMyAchievements() {
    return guardUsersRequest(sessionRepository, (session) async {
      final awards = await _readAllPages(
        (page) =>
            gamificationApi.getMyAchievements(session.accessToken, page: page),
      );
      final ownAwards = {
        for (final award in awards)
          if (_isOwnAward(award, session.accountId)) award.id: award,
      };
      if (ownAwards.isEmpty) return const [];
      final catalog = await _readAllPages(
        (page) => gamificationApi.getAchievementCatalog(
          session.accessToken,
          page: page,
        ),
      );
      final definitions = {
        for (final achievement in catalog) achievement.id: achievement,
      };

      // Only the individual medals of the user, as in the student app
      return ownAwards.values
          .where((award) => definitions.containsKey(award.achievementId))
          .map(
            (award) => MyAchievement(
              awardId: award.id,
              name: definitions[award.achievementId]!.name,
              metric: definitions[award.achievementId]!.metric,
            ),
          )
          .toList();
    });
  }

  @override
  Future<List<Achievement>> getAchievementCatalog() {
    return guardUsersRequest(sessionRepository, (session) async {
      final awards = await _readAllPages(
        (page) =>
            gamificationApi.getMyAchievements(session.accessToken, page: page),
      );
      final definitions = await _readAllPages(
        (page) => gamificationApi.getAchievementCatalog(
          session.accessToken,
          page: page,
          scope: _individualScope,
        ),
      );
      final awardsByAchievement = <String, AchievementAward>{};
      for (final dto in awards) {
        final achievementId = dto.achievementId;
        if (achievementId == null || !_isOwnAward(dto, session.accountId)) {
          continue;
        }
        final award = AchievementAward(
          id: dto.id,
          beneficiaryId: session.accountId,
          awardedAt: DateTime.parse(dto.awardedAt),
        );
        final currentAward = awardsByAchievement[achievementId];
        if (currentAward == null || _comesBefore(award, currentAward)) {
          awardsByAchievement[achievementId] = award;
        }
      }

      final entries = <String, Achievement>{};
      for (final definition in definitions) {
        if (definition.scope != _individualScope) continue;
        final award = awardsByAchievement[definition.id];
        if (definition.active || award != null) {
          entries[definition.id] = _toAchievement(definition, award);
        }
      }
      return entries.values.toList();
    });
  }

  @override
  Future<Achievement> getAchievementDetail(Achievement selected) {
    return guardUsersRequest(sessionRepository, (session) async {
      final award = selected.award;
      if (award != null && award.beneficiaryId != session.accountId) {
        throw const UsersException(UsersError.sessionExpired);
      }
      final definition = await gamificationApi.getAchievement(
        session.accessToken,
        selected.achievementId,
      );
      if (definition.id != selected.achievementId ||
          definition.scope != _individualScope ||
          (!definition.active && award == null)) {
        throw const UsersException(UsersError.notFound);
      }
      return _toAchievement(definition, award);
    });
  }

  static bool _isOwnAward(AchievementAwardDto award, int accountId) =>
      award.scope == _individualScope && award.beneficiaryId == accountId;

  static bool _comesBefore(AchievementAward award, AchievementAward current) {
    final byDate = award.awardedAt.compareTo(current.awardedAt);
    return byDate > 0 || (byDate == 0 && award.id.compareTo(current.id) < 0);
  }

  static Achievement _toAchievement(
    AchievementDto definition,
    AchievementAward? award,
  ) => Achievement(
    achievementId: definition.id,
    name: definition.name,
    description: definition.description,
    metric: definition.metric,
    target: definition.target,
    active: definition.active,
    award: award,
  );

  static Future<List<T>> _readAllPages<T>(
    Future<List<T>> Function(int page) fetchPage,
  ) async {
    // The backend returns a bare list. A full page can be the last one.
    final items = <T>[];
    for (var page = 0; ; page++) {
      final current = await fetchPage(page);
      items.addAll(current);
      if (current.length < GamificationApi.pageSize) return items;
    }
  }
}
