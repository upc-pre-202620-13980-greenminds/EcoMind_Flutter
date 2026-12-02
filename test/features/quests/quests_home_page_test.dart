import 'quest_test_dependencies.dart';

import 'dart:async';

import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/core/theme.dart';
import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest_filters.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_progress_page.dart';
import 'package:ecomind_parents/features/quests/presentation/quests_home_page.dart';
import 'package:ecomind_parents/features/users/domain/family.dart';
import 'package:ecomind_parents/features/users/domain/family_member.dart';
import 'package:ecomind_parents/features/users/domain/family_role.dart';
import 'package:ecomind_parents/features/users/domain/user_profile.dart';
import 'package:ecomind_parents/features/users/presentation/family/family_state.dart';
import 'package:ecomind_parents/features/users/presentation/family/family_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/notifications/notifications_state.dart';
import 'package:ecomind_parents/features/users/presentation/notifications/notifications_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_state.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'quest_party_panel_test.dart' show FakeParty;
import 'family_plan_fakes.dart' show FakeFamilyPlans;

void main() {
  final profile = _Profile();

  Future<void> openHome(
    WidgetTester tester,
    _Quests quests, {
    Family? family,
  }) async {
    final familyViewModel = _FamilyViewModel(family);
    addTearDown(familyViewModel.dispose);
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    getIt.registerSingleton<ProfileViewModel>(profile);
    getIt.registerSingleton<NotificationsViewModel>(_Notifications());
    addTearDown(getIt.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es', '419'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: const MaterialTheme(ecoMindTextTheme).light(),
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData.fromView(tester.view)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: QuestsHomePage(
              profile: profile,
              familyViewModel: familyViewModel,
              viewModel: homeModel(quests),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows progress, grouped history and opens the family plan builder',
    (tester) async {
      var rewardRefreshes = 0;
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: QuestProgressPage(
              viewModel: progressModel(_Quests(hasPending: true)),
              onRewardsChanged: () async {
                rewardRefreshes++;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Ahorren energía en casa'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is LinearProgressIndicator && widget.value == 0.4,
        ),
        findsOneWidget,
      );
      expect(find.text('Family Quest'), findsOneWidget);

      await tester.tap(find.text('Create family plan'));
      await tester.pumpAndSettle();
      expect(find.text('Add quests'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();
      expect(rewardRefreshes, 1);

      final history = find.text('View history');
      await tester.scrollUntilVisible(history, 150);
      await tester.tap(history);
      await tester.pumpAndSettle();
      expect(find.text('Quest history'), findsOneWidget);
      expect(find.text(_Quests.recommended.title), findsOneWidget);
      await tester.tap(find.byTooltip('Show other completions'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hide other completions'), findsOneWidget);
    },
  );

  testWidgets('keeps progress visible while refreshing on tab return', (
    tester,
  ) async {
    final active = ValueNotifier(true);
    addTearDown(active.dispose);
    final quests = _Quests(hasPending: true)
      ..loadingProgress = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: active,
            builder: (context, isActive, _) => QuestProgressPage(
              isActive: isActive,
              viewModel: progressModel(quests),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    quests.loadingProgress!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Ahorren energía en casa'), findsOneWidget);

    quests.loadingProgress = Completer<void>();
    active.value = false;
    await tester.pump();
    active.value = true;
    await tester.pump();
    expect(find.text('Ahorren energía en casa'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    quests.loadingProgress!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('greets the parent and resumes the saved assignment', (
    tester,
  ) async {
    final quests = _Quests(hasPending: true);
    await openHome(tester, quests);
    expect(find.text('Bienvenido de vuelta, Diego'), findsOneWidget);
    final heading = tester.widget<Text>(
      find.text('Continúa donde te quedaste'),
    );
    expect(heading.style!.fontWeight, FontWeight.w400);
    expect(find.text('5 min · Desde 8 años'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Continuar reto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar reto'));
    await tester.pumpAndSettle();
    expect(quests.openedAssignmentId, 35);
    final activity = tester.widget<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(activity.value, isTrue);
  });

  testWidgets('keeps invitations above learning and opens the restored inbox', (
    tester,
  ) async {
    await openHome(tester, _Quests(hasPending: false));
    final learning = find.text('Aprendizaje');
    await tester.scrollUntilVisible(
      learning,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    final invitations = find.text('Invitaciones a misiones');
    expect(invitations, findsOneWidget);
    expect(
      tester.getTopLeft(invitations).dy,
      lessThan(tester.getTopLeft(learning).dy),
    );
    await tester.ensureVisible(invitations);
    await tester.tap(invitations);
    await tester.pumpAndSettle();
    expect(find.text('No tienes invitaciones pendientes.'), findsOneWidget);
  });

  testWidgets('omits the pending section and opens title search', (
    tester,
  ) async {
    final quests = _Quests(hasPending: false);
    await openHome(tester, quests);
    expect(find.text('Continúa donde te quedaste'), findsNothing);
    expect(find.text('Continuar reto'), findsNothing);

    await tester.tap(find.text('Buscar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'agua');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(quests.searchedTitle, 'agua');
    expect(find.text(_Quests.recommended.title), findsOneWidget);

    await tester.tap(find.byTooltip('Filtros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Actividades'));
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(quests.searchedTitle, 'agua');
    expect(quests.searchedFilters.types, {'ACTIVITIES'});

    await tester.tap(find.byTooltip('Filtros'));
    await tester.pumpAndSettle();
    final selected = find.widgetWithText(CheckboxListTile, 'Actividades');
    expect(tester.widget<CheckboxListTile>(selected).value, isTrue);
  });

  testWidgets(
    'rotates and swipes between the pending quest and the daily quest',
    (tester) async {
      final quests = _Quests(hasPending: true, hasDaily: true);
      await openHome(tester, quests);
      final carousel = find.byType(PageView);
      final controller = tester.widget<PageView>(carousel).controller!;
      expect(controller.page, 0);
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      expect(find.text('Reto diario').hitTestable(), findsOneWidget);

      await tester.drag(carousel, const Offset(270, 0));
      await tester.pumpAndSettle();
      expect(controller.page, 0);
      expect(find.text('Continúa donde te quedaste'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final dailyIndicator = find.byTooltip('Reto diario');
      await tester.ensureVisible(dailyIndicator);
      await tester.pumpAndSettle();
      await tester.tap(dailyIndicator);
      await tester.pumpAndSettle();
      final continueDaily = find.descendant(
        of: carousel,
        matching: find.text('Continuar reto'),
      );
      expect(controller.page, 1);
      await tester.ensureVisible(continueDaily);
      await tester.pumpAndSettle();
      await tester.tap(continueDaily);
      await tester.pumpAndSettle();
      expect(quests.openedAssignmentId, 36);
    },
  );

  testWidgets('hides family activity when members have no activity records', (
    tester,
  ) async {
    await openHome(
      tester,
      _Quests(hasPending: false),
      family: const Family(
        id: 1,
        name: 'Familia',
        commitment: '',
        members: [
          FamilyMember(
            id: 1,
            userId: 10,
            name: 'Diego',
            role: FamilyRole.parent,
            socialRole: SocialRole.parent,
            isCurrentUser: true,
          ),
          FamilyMember(
            id: 2,
            userId: 20,
            name: 'Lucía',
            role: FamilyRole.child,
            socialRole: SocialRole.student,
            isCurrentUser: false,
          ),
          FamilyMember(
            id: 3,
            userId: 30,
            name: 'Mateo',
            role: FamilyRole.child,
            socialRole: SocialRole.student,
            isCurrentUser: false,
          ),
        ],
      ),
    );

    expect(find.text('My family activity'), findsNothing);
    expect(find.text('Lucía'), findsNothing);
    expect(find.text('Mateo'), findsNothing);
    expect(find.text('No registred activity'), findsNothing);
  });

  testWidgets('shows detail, activities and rewards in separate stages', (
    tester,
  ) async {
    final quests = _Quests(hasPending: false);
    await openHome(tester, quests);
    quests.loadingDetails = Completer<void>();
    await tester.tap(find.text(_Quests.recommended.title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('RETO'), findsOneWidget);
    expect(find.text('agua'), findsOneWidget);
    expect(find.text(_Quests.recommended.description), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(quests.detailsLoads, 0);

    await tester.tap(find.text('Empezar reto'));
    await tester.pump();
    expect(quests.detailsLoads, 1);
    expect(quests.started, isFalse);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final back = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_left),
    );
    expect(back.onPressed, isNotNull);
    quests.loadingDetails!.complete();
    await tester.pumpAndSettle();
    expect(find.text('0 % completado'), findsOneWidget);
    quests.savingCheck = Completer<void>();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    expect(find.text('0 % completado'), findsOneWidget);
    quests.savingCheck!.complete();
    await tester.pumpAndSettle();
    expect(find.text('100 % completado'), findsOneWidget);
    expect(quests.detailsLoads, 2);

    await tester.tap(find.text('Finalizar reto'));
    await tester.pumpAndSettle();
    expect(find.text('¡Reto completado!\n¡Buen trabajo!'), findsOneWidget);
    expect(find.text('+20 EcoPoints'), findsOneWidget);
    expect(find.text('+3 gemas'), findsOneWidget);
    final previousProfileLoads = profile.loads;
    await tester.tap(find.text('¡Genial!'));
    await tester.pumpAndSettle();
    expect(profile.loads, previousProfileLoads + 1);
  });
}

class _FamilyViewModel extends ChangeNotifier implements FamilyViewModel {
  _FamilyViewModel(Family? family)
    : state = FamilyState(family: family, hasLoaded: true);

  @override
  final FamilyState state;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends ChangeNotifier implements ProfileViewModel {
  int loads = 0;
  @override
  Future<void> loadProfile() async {
    loads++;
  }

  @override
  final state = const ProfileState(
    profile: UserProfile(
      id: 1,
      name: 'Diego',
      socialRole: SocialRole.parent,
      streak: 0,
      lastStreakDate: null,
      ecopoints: 16,
      gemBalance: 360,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Notifications extends ChangeNotifier implements NotificationsViewModel {
  @override
  final state = const NotificationsState();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Quests implements QuestRepository {
  @override
  void invalidateCatalog() {}
  _Quests({required this.hasPending, this.hasDaily = false});

  @override
  final collaborative = FakeParty();
  @override
  late final familyPlans = FakeFamilyPlans(this);

  Completer<void>? loadingProgress;

  @override
  Future<List<QuestProgressEntry>> getProgress() async {
    await loadingProgress?.future;
    return [
      (
        quest: _pending.quest,
        assignment: const QuestAssignment(
          id: 35,
          questId: 1,
          status: 'IN_PROGRESS',
          progress: 40,
        ),
      ),
      for (var day = 1; day <= 2; day++)
        (
          quest: recommended,
          assignment: QuestAssignment(
            id: 40 + day,
            questId: recommended.id,
            status: 'COMPLETED',
            progress: 100,
            endDate: DateTime(2026, 11, day),
          ),
        ),
    ];
  }

  static const recommended = Quest(
    id: 2,
    title: 'Detecten fugas de agua',
    description: 'Revisen juntos los caños de casa.',
    theme: 'CHECKBOX',
    type: 'ACTIVITIES',
    minutes: 5,
    age: 8,
    category: 'WATER',
    ecopoints: 20,
    gems: 3,
  );
  static const _pending = (
    quest: Quest(
      id: 1,
      title: 'Ahorren energía en casa',
      description: 'Elijan dos hábitos para ahorrar electricidad.',
      theme: 'COLLABORATIVE',
      type: 'COLLABORATIVE',
    ),
    assignment: QuestAssignment(id: 35, questId: 1, status: 'IN_PROGRESS'),
  );

  final bool hasPending;
  final bool hasDaily;
  static const _daily = (
    quest: Quest(
      id: 3,
      title: 'Separen sus residuos',
      description: 'Clasifiquen los residuos de hoy.',
      theme: 'CHECKBOX',
      type: 'DAILY_QUEST',
    ),
    assignment: QuestAssignment(id: 36, questId: 3, status: 'IN_PROGRESS'),
  );
  int? openedAssignmentId;
  String? searchedTitle;
  QuestFilters searchedFilters = const QuestFilters();
  bool started = false;
  bool checked = false;
  Completer<void>? savingCheck;
  Completer<void>? loadingDetails;
  int detailsLoads = 0;

  @override
  Future<List<Quest>> getCatalog() async => [recommended, _pending.quest];

  @override
  Future<List<PendingQuest>> getPending() async => [
    if (hasPending) _pending,
    if (hasDaily) _daily,
  ];

  @override
  Future<List<Quest>> search(
    String title, {
    QuestFilters filters = const QuestFilters(),
  }) async {
    searchedTitle = title;
    searchedFilters = filters;
    return [recommended];
  }

  @override
  Future<QuestDetails> getDetails(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
    int? expectedSessionId,
  }) async {
    detailsLoads++;
    await loadingDetails?.future;
    openedAssignmentId = knownAssignment?.id ?? assignmentId;
    if (quest == recommended) {
      return (
        assignment: !started
            ? null
            : QuestAssignment(
                id: 51,
                questId: quest.id,
                status: checked ? 'READY_TO_COMPLETE' : 'IN_PROGRESS',
                progress: checked ? 100 : 0,
              ),
        activities: [
          QuestActivity(
            description: 'Revisen los caños',
            type: 'CHECKBOX',
            assignmentId: started ? 71 : null,
            isComplete: checked,
            minCharacters: 1,
          ),
        ],
      );
    }
    return (
      assignment: _pending.assignment,
      activities: const [
        QuestActivity(
          description: 'Apaguen las luces',
          type: 'CHECKBOX',
          assignmentId: 72,
          isComplete: true,
          minCharacters: 1,
        ),
      ],
    );
  }

  @override
  Future<QuestAssignment> start(int questId) async {
    expect(questId, recommended.id);
    started = true;
    return QuestAssignment(id: 51, questId: questId, status: 'IN_PROGRESS');
  }

  @override
  Future<({QuestAssignment assignment, bool isComplete, String? response})>
  submit(int activityId, Map<String, Object> value) async {
    expect(activityId, 71);
    await savingCheck?.future;
    checked = value['checked'] == true;
    return (
      assignment: QuestAssignment(
        id: 51,
        questId: recommended.id,
        status: checked ? 'READY_TO_COMPLETE' : 'IN_PROGRESS',
        progress: checked ? 100 : 0,
      ),
      isComplete: checked,
      response: null,
    );
  }

  @override
  Future<void> finish(int assignmentId) async {
    expect(assignmentId, 51);
    expect(checked, isTrue);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
