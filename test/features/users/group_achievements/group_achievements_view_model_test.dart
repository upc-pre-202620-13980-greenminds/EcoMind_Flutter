import 'dart:async';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/users/application/group_achievements/group_achievements_use_cases.dart';
import 'package:ecomind_parents/features/users/domain/group_achievements/group_achievement.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/group_achievements/group_achievements_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'group_achievements_fakes.dart';

void main() {
  late TestGroupAchievementsRepository repository;
  late TestSessions sessions;
  late GroupAchievementsViewModel viewModel;

  setUp(() {
    repository = TestGroupAchievementsRepository()..load = (_) async => [];
    sessions = TestSessions();
    viewModel = GroupAchievementsViewModel(
      useCases: GroupAchievementsUseCases(repository: repository),
      sessions: sessions,
    );
    addTearDown(viewModel.dispose);
  });

  test('shows no groups without attempting to read achievements', () async {
    repository.groups = [];
    repository.load = (_) async => fail('No group was selected');

    await viewModel.loadGroups();
    expect(viewModel.state.groups, isEmpty);
    expect(viewModel.state.selectedGroup, isNull);
    expect(viewModel.state.error, isNull);
    expect(viewModel.state.isLoading, isFalse);
  });

  test(
    'ignores a late family response when a community has the same id',
    () async {
      final familyRequested = Completer<void>();
      final familyResponse = Completer<List<GroupAchievement>>();
      final award = GroupAchievement(
        name: 'Community',
        awardedAt: DateTime.utc(2026),
      );
      repository.groups = [communityGroup, familyGroup, otherCommunity];
      repository.load = (group) async {
        if (group == familyGroup.key) {
          familyRequested.complete();
          return familyResponse.future;
        }
        expect(group, communityGroup.key);
        return [award];
      };

      final initialLoad = viewModel.loadGroups();
      await familyRequested.future;
      expect(viewModel.state.selectedGroup, familyGroup);
      expect(viewModel.state.isLoading, isTrue);

      await viewModel.selectGroup(communityGroup.key);
      familyResponse.complete([const GroupAchievement(name: 'Late family')]);
      await initialLoad;
      expect(viewModel.state.selectedGroup, communityGroup);
      expect(viewModel.state.achievements, [award]);
    },
  );

  test('clears awards on a denied read and refreshes memberships', () async {
    final existing = GroupAchievement(
      name: 'Earned',
      awardedAt: DateTime.utc(2026),
    );
    repository.load = (_) async => [existing];
    await viewModel.loadGroups();
    expect(viewModel.state.achievements, [existing]);

    repository.load = (_) async =>
        throw const UsersException(UsersError.forbidden);
    await viewModel.retry();
    expect(viewModel.state.achievements, isEmpty);
    expect(viewModel.state.selectedGroup, familyGroup);
    expect(viewModel.state.error, UsersError.forbidden);

    repository.groups = [communityGroup];
    repository.load = (group) async {
      expect(group, communityGroup.key);
      return [];
    };
    await viewModel.loadGroups();
    expect(viewModel.state.selectedGroup, communityGroup);
    expect(viewModel.state.error, isNull);
  });

  test('retries a connection failure for the selected group', () async {
    repository.load = (_) async =>
        throw const UsersException(UsersError.connection);
    await viewModel.loadGroups();
    expect(viewModel.state.error, UsersError.connection);
    expect(viewModel.state.selectedGroup, familyGroup);

    const pending = GroupAchievement(name: 'Pending');
    repository.load = (group) async {
      expect(group, familyGroup.key);
      return [pending];
    };
    await viewModel.retry();
    expect(viewModel.state.error, isNull);
    expect(viewModel.state.achievements, [pending]);
  });

  test(
    'clears all group context if the session changes during an award read',
    () async {
      final requested = Completer<void>();
      final response = Completer<List<GroupAchievement>>();
      repository.load = (_) {
        requested.complete();
        return response.future;
      };

      final load = viewModel.loadGroups();
      await requested.future;
      await sessions.saveSession(
        Session(
          accessToken: 'another-test-token',
          accountId: 2,
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );
      response.complete([const GroupAchievement(name: 'Previous account')]);
      await load;

      expect(viewModel.state.error, UsersError.sessionExpired);
      expect(viewModel.state.groups, isEmpty);
      expect(viewModel.state.selectedGroup, isNull);
      expect(viewModel.state.achievements, isEmpty);
    },
  );
}
