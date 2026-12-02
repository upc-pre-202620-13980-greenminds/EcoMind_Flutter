import 'dart:async';

import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/iam/presentation/sign_in/sign_in_page.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/achievement_repository.dart';
import 'package:ecomind_parents/features/users/domain/my_achievement.dart';
import 'package:ecomind_parents/features/users/domain/user_profile.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/family/family_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_page.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_state.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/report/weekly_report_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _earned = Achievement(
  achievementId: 'earned-definition',
  name: 'Archived achievement',
  active: false,
  award: AchievementAward(
    id: 'test-award',
    beneficiaryId: 8,
    awardedAt: DateTime(2026, 10, 1),
  ),
);
const _pending = Achievement(
  achievementId: 'pending-definition',
  name: 'Pending achievement',
  description: 'Test description',
  metric: 'LONGEST_STREAK',
  target: 7,
);

void main() {
  late _Achievements repository;

  setUp(() async {
    repository = _Achievements();
    setupDependencies();
    await getIt.unregister<AchievementRepository>();
    getIt.registerSingleton<AchievementRepository>(repository);
  });

  tearDown(() async => getIt.reset());

  testWidgets(
    'profile preview stays at three and the catalog keeps the selected tab',
    (tester) async {
      final profile = _ProfileModel(
        medals: const [
          MyAchievement(awardId: '1', name: 'Preview one'),
          MyAchievement(awardId: '2', name: 'Preview two'),
          MyAchievement(awardId: '3', name: 'Preview three'),
          MyAchievement(awardId: '4', name: 'Preview four'),
        ],
      );
      final initialLoad = Completer<List<Achievement>>();
      repository.catalog = () => initialLoad.future;
      await _pumpProfile(tester, profile);
      expect(find.text('Preview three'), findsOneWidget);
      expect(find.text('Preview four'), findsNothing);

      await _openCatalog(tester);
      expect(
        find.byType(CircularProgressIndicator).hitTestable(),
        findsOneWidget,
      );
      initialLoad.complete([_earned, _pending]);
      await tester.pumpAndSettle();
      expect(find.text('Earned · 1').hitTestable(), findsOneWidget);
      expect(find.text('Pending · 1').hitTestable(), findsOneWidget);

      await tester.tap(find.text(_earned.name).hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Archived').hitTestable(), findsOneWidget);
      expect(find.text('Date earned').hitTestable(), findsOneWidget);
      final detailContext = tester.element(
        find.text('Date earned').hitTestable(),
      );
      final date = MaterialLocalizations.of(detailContext)
          .formatFullDate(_earned.awardedAt!);
      expect(find.text(date).hitTestable(), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pending · 1').hitTestable());
      await tester.pumpAndSettle();
      await tester.tap(find.text(_pending.name).hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Pending').hitTestable(), findsOneWidget);
      expect(find.text('Test description').hitTestable(), findsOneWidget);
      expect(
        find.text('Reach a streak of 7 days').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('Date earned').hitTestable(), findsNothing);

      await tester.tap(find.byTooltip('Back').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text(_pending.name).hitTestable(), findsOneWidget);
      expect(find.text(_earned.name).hitTestable(), findsNothing);
      expect(repository.catalogLoads, 1);
    },
  );

  testWidgets(
    'an empty or failed preview retains the link and failed loads can retry',
    (tester) async {
      final profile = _ProfileModel();
      repository.catalog = () async =>
          throw const UsersException(UsersError.connection);
      await _pumpProfile(tester, profile);
      expect(find.text('You have no medals yet.'), findsOneWidget);
      profile.failPreview();
      await tester.pump();
      expect(find.text('You have no medals yet.'), findsNothing);

      await _openCatalog(tester);
      await tester.pumpAndSettle();
      expect(
        find.text('Could not connect to the server. Try again.'),
        findsOneWidget,
      );
      repository.catalog = () async => [_pending];
      await tester.tap(find.text('Retry').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Earned · 0').hitTestable(), findsOneWidget);
      expect(
        find.text('You have no medals yet.').hitTestable(),
        findsOneWidget,
      );

      await tester.tap(find.text('Pending · 1').hitTestable());
      await tester.pumpAndSettle();
      repository.detail = (_) async =>
          throw const UsersException(UsersError.connection);
      await tester.tap(find.text(_pending.name).hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Retry').hitTestable(), findsOneWidget);
      repository.detail = (_) async =>
          throw const UsersException(UsersError.notFound);
      await tester.tap(find.text('Retry').hitTestable());
      await tester.pumpAndSettle();
      expect(
        find.text('This achievement is no longer available.').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('Retry').hitTestable(), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      repository.catalog = () async => [];
      await _openCatalog(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pending · 0').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('You have no pending achievements.'), findsOneWidget);
    },
  );

  testWidgets(
    'an expired session leaves no achievements route behind Sign in',
    (tester) async {
      final profile = _ProfileModel();
      repository.detail = (_) async =>
          throw const UsersException(UsersError.sessionExpired);
      repository.catalog = () async => [_earned];
      await _pumpProfile(tester, profile);
      await _openCatalog(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text(_earned.name).hitTestable());
      await tester.pumpAndSettle();
      expect(profile.signedOut, isTrue);
      expect(profile.state.achievements, isEmpty);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(find.byType(ProfilePage), findsNothing);
      expect(
        Navigator.of(tester.element(find.byType(SignInPage))).canPop(),
        isFalse,
      );
    },
  );
}

Future<void> _pumpProfile(WidgetTester tester, _ProfileModel profile) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ProfilePage(
          viewModel: profile,
          familyViewModel: getIt<FamilyViewModel>(),
          weeklyReportViewModel: getIt<WeeklyReportViewModel>(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openCatalog(WidgetTester tester) async {
  final viewAll = find.text('View all');
  await tester.ensureVisible(viewAll);
  await tester.tap(viewAll.hitTestable());
  await tester.pump();
}

class _ProfileModel extends ChangeNotifier implements ProfileViewModel {
  _ProfileModel({List<MyAchievement> medals = const []})
    : state = ProfileState(profile: _profile, achievements: medals);

  static const _profile = UserProfile(
    id: 8,
    name: 'Test profile',
    socialRole: SocialRole.student,
    streak: 0,
    lastStreakDate: null,
    ecopoints: 0,
    gemBalance: 0,
  );
  bool signedOut = false;

  @override
  ProfileState state;

  void failPreview() {
    state = state.copyWith(achievementsFailed: true);
    notifyListeners();
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
    state = ProfileState();
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Achievements implements AchievementRepository {
  Future<List<Achievement>> Function() catalog = () async => [];
  Future<Achievement> Function(Achievement) detail = (selected) async =>
      selected;
  int catalogLoads = 0;

  @override
  Future<List<Achievement>> getAchievementCatalog() {
    catalogLoads++;
    return catalog();
  }

  @override
  Future<Achievement> getAchievementDetail(Achievement selected) =>
      detail(selected);

  @override
  Future<List<MyAchievement>> getMyAchievements() async => [];
}
