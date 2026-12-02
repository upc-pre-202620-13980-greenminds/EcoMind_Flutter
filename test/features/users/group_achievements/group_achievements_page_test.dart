import 'dart:async';

import 'package:ecomind_parents/core/theme.dart';
import 'package:ecomind_parents/features/users/application/group_achievements/group_achievements_use_cases.dart';
import 'package:ecomind_parents/features/users/domain/group_achievements/group_achievement.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/group_achievements/group_achievements_page.dart';
import 'package:ecomind_parents/features/users/presentation/group_achievements/group_achievements_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'group_achievements_fakes.dart';

void main() {
  late TestGroupAchievementsRepository repository;
  late GroupAchievementsViewModel viewModel;

  setUp(() {
    repository = TestGroupAchievementsRepository();
    viewModel = GroupAchievementsViewModel(
      useCases: GroupAchievementsUseCases(repository: repository),
      sessions: TestSessions(),
    );
    addTearDown(viewModel.dispose);
  });

  Future<void> openPage(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    VoidCallback? onSignIn,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        theme: const MaterialTheme(ecoMindTextTheme).light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: GroupAchievementsPage(
            viewModel: viewModel,
            onSignIn: onSignIn ?? () {},
          ),
        ),
      ),
    );
  }

  testWidgets(
    'shows a local date and keeps the community context through loading and empty',
    (tester) async {
      final awardedAt = DateTime.utc(2026, 11, 29, 3);
      final communityResponse = Completer<List<GroupAchievement>>();
      repository.groups = [familyGroup, communityGroup, otherCommunity];
      repository.load = (group) async {
        if (group == communityGroup.key) return communityResponse.future;
        expect(group, familyGroup.key);
        return [
          GroupAchievement(awardedAt: awardedAt),
          const GroupAchievement(
            name: 'Family goal',
            description: 'Finish one quest',
          ),
        ];
      };

      await openPage(tester);
      await tester.pumpAndSettle();
      expect(find.text(familyGroup.name), findsOneWidget);
      expect(find.text('Achievement'), findsOneWidget);
      final localDate = DateFormat.yMMMd('en').format(awardedAt.toLocal());
      expect(find.text('Awarded $localDate'), findsOneWidget);
      expect(find.text('Earned'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Finish one quest'), findsOneWidget);

      await tester.tap(find.text('View community achievements'));
      await tester.pumpAndSettle();
      expect(find.text(otherCommunity.name), findsOneWidget);
      await tester.tap(find.text(communityGroup.name));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(communityGroup.name), findsOneWidget);
      expect(find.text('Community achievements'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Family goal'), findsNothing);

      communityResponse.complete(const [
        GroupAchievement(name: 'Community pending'),
      ]);
      await tester.pumpAndSettle();
      expect(find.text(communityGroup.name), findsOneWidget);
      expect(
        find.text('This community has not earned any achievements yet.'),
        findsOneWidget,
      );
      expect(find.text('Community pending'), findsNothing);
    },
  );

  testWidgets('refreshes groups on denial and delegates sign-in in Spanish', (
    tester,
  ) async {
    var signInCalls = 0;
    repository.load = (_) async =>
        throw const UsersException(UsersError.forbidden);
    await openPage(
      tester,
      locale: const Locale('es', '419'),
      onSignIn: () => signInCalls++,
    );
    await tester.pumpAndSettle();
    expect(find.text('Logros grupales'), findsOneWidget);
    expect(find.text(familyGroup.name), findsOneWidget);
    expect(
      find.text('Ya no tienes permiso para ver los logros de este grupo.'),
      findsOneWidget,
    );

    repository.load = (_) async =>
        throw const UsersException(UsersError.sessionExpired);
    await tester.tap(find.text('Actualizar grupos'));
    await tester.pumpAndSettle();
    expect(find.text(familyGroup.name), findsNothing);
    expect(
      find.text('Inicia sesión para consultar los logros de tus grupos.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(TextButton));
    expect(signInCalls, 1);
    expect(tester.takeException(), isNull);
  });
}
