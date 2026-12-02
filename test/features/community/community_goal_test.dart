import 'package:ecomind_parents/features/community/application/get_community_goal_panel_use_case.dart';
import 'package:ecomind_parents/features/community/application/create_community_goal_use_case.dart';
import 'package:ecomind_parents/features/community/application/join_community_goal_use_case.dart';
import 'package:ecomind_parents/features/community/community_view_model_factory.dart';
import 'package:ecomind_parents/features/community/infrastructure/community_repository_impl.dart';
import 'package:ecomind_parents/features/community/domain/event_participation.dart';

import 'dart:async';
import 'dart:convert';

import 'package:ecomind_parents/features/community/domain/community.dart';
import 'package:ecomind_parents/features/community/domain/community_goal_repository.dart';
import 'package:ecomind_parents/features/community/presentation/community_goal_card.dart';
import 'package:ecomind_parents/features/community/presentation/community_goal_view_model.dart';
import 'package:ecomind_parents/features/community/presentation/local_community_page.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('returning to Community reloads progress from the backend', (
    tester,
  ) async {
    final api = _Goals()..current = _panel(goal: _goal(), joined: true);
    final repository = _PageGoals(api);
    final active = ValueNotifier(true);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: active,
            builder: (_, isActive, _) => LocalCommunityPage(
              community: const Community(
                id: 7,
                name: 'Local',
                description: '',
                locality: 'Lima',
              ),
              viewModels: CommunityViewModelFactory(repository: repository),
              isActive: isActive,
              onBack: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community Goal: Complete 100 Energy Quests'));
    await tester.pumpAndSettle();
    expect(find.text('38 out of 100'), findsOneWidget);
    active.value = false;
    await tester.pumpAndSettle();
    api.current = _panel(goal: _goal(progress: 80), joined: true);
    active.value = true;
    await tester.pumpAndSettle();
    expect(find.text('80 out of 100'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    active.dispose();
  });
  test(
    'local creation stays disabled even when a panel says can_create',
    () async {
      final api = _Goals()..current = _panel(canCreate: true);
      final vm = _vm(api, isTopic: false);
      await vm.refresh();
      expect(vm.canCreate, isFalse);
      expect(await vm.create(), isFalse);
      expect(api.creations, 0);
      vm.dispose();
    },
  );

  test(
    'topic member cannot create and another active goal blocks joining',
    () async {
      final api = _Goals()..current = _panel();
      final vm = _vm(api);
      await vm.refresh();
      expect(await vm.create(), isFalse);
      api.current = _panel(goal: _goal(), otherActive: true);
      await vm.refresh();
      expect(await vm.join(), isFalse);
      api.current = _panel(canCreate: true, otherActive: true);
      await vm.refresh();
      expect(await vm.create(), isFalse);
      expect(api.joins, 0);
      expect(api.creations, 0);
      vm.dispose();
    },
  );

  test('join updates enrollment without adding quest progress and blocks duplicate sends', () async {
    final api = _Goals()..current = _panel(goal: _goal());
    final vm = _vm(api);
    await vm.refresh();
    api.pendingWrite = Completer<void>();
    final joining = vm.join();
    expect(vm.saving, isTrue);
    expect(await vm.join(), isFalse);
    api.pendingWrite!.complete();
    expect(await joining, isTrue);
    expect(vm.panel!.joined, isTrue);
    expect(vm.panel!.goal!.progress, 38);
    expect(vm.panel!.goal!.participants, 5);
    expect(await vm.join(), isFalse);
    expect(api.joins, 1);
    vm.dispose();
  });

  test('creation sends selected topic and reads the server target and auto enrollment', () async {
    final api = _Goals()..current = _panel(canCreate: true);
    final vm = _vm(api);
    await vm.refresh();
    vm.selectTopic(CommunityGoalTopic.energy);
    expect(await vm.create(), isTrue);
    expect(api.createdTopic, CommunityGoalTopic.energy);
    expect(vm.panel!.joined, isTrue);
    expect(vm.panel!.goal!.target, 100);
    expect(vm.expanded, isTrue);
    vm.dispose();
  });

  test(
    'a failed read after create cannot resend the committed operation',
    () async {
      final api = _Goals()..current = _panel(canCreate: true);
      final vm = _vm(api);
      await vm.refresh();
      api.failReadAfterWrite = true;
      expect(await vm.create(), isTrue);
      expect(vm.panel, isNull);
      expect(vm.error, isNotNull);
      expect(await vm.create(), isFalse);
      api.failReadAfterWrite = false;
      await vm.refresh();
      expect(vm.panel!.joined, isTrue);
      expect(api.creations, 1);
      vm.dispose();
    },
  );

  test('late reads cannot replace a newer panel', () async {
    final first = Completer<CommunityGoalPanel>();
    final second = Completer<CommunityGoalPanel>();
    final api = _Goals()..reads = [first.future, second.future];
    final vm = _vm(api);
    final oldRead = vm.refresh();
    final newRead = vm.refresh();
    second.complete(_panel(goal: _goal(progress: 80)));
    await newRead;
    first.complete(_panel(goal: _goal(progress: 2)));
    await oldRead;
    expect(vm.panel!.goal!.progress, 80);
    vm.dispose();
  });

  test('authenticated API parses panel flags and sends only supported command fields', () async {
    final repository = CommunityRepositoryImpl(sessionRepository: _Sessions());
    await http.runWithClient(
      () async {
        final panel = await repository.getGoalPanel(7);
        expect(panel.canCreate, isFalse);
        expect(panel.joined, isTrue);
        expect(panel.goal!.participants, 5);
        expect(panel.goal!.topic, 'energy');
        await repository.createGoal(7, CommunityGoalTopic.energy);
        await repository.joinGoal(12);
      },
      () => MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer synthetic');
        if (request.method == 'GET') {
          expect(request.url.path, '/api/v1/Community/Community-goals/Panel');
          expect(request.url.queryParameters, {'community_id': '7'});
          return http.Response(
            jsonEncode({
              'goal': {
                'id': 12,
                'community_id': 7,
                'topic': 'energy',
                'title': 'Complete 100 energy quests',
                'target': 100,
                'progress': 38,
                'participants': 5,
                'status': 'active',
              },
              'can_create': false,
              'joined': true,
              'other_goal_active': false,
              'member_count': 10,
              'target_preview': 100,
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/Participants')) {
          expect(
            request.url.path,
            '/api/v1/Community/Community-goals/12/Participants',
          );
          expect(request.body, isEmpty);
        } else {
          expect(request.url.path, '/api/v1/Community/Community-goals');
          expect(jsonDecode(request.body), {
            'community_id': 7,
            'topic': 'energy',
          });
        }
        return http.Response('{}', 200);
      }),
    );
  });

  testWidgets('goal card shows milestones, participants and functional join', (
    tester,
  ) async {
    final api = _Goals()..current = _panel(goal: _goal());
    final vm = _vm(api, isTopic: false);
    await vm.refresh();
    vm.toggleExpanded();
    await _mount(tester, vm);
    expect(
      find.text('Community Goal: Complete 100 Energy Quests'),
      findsOneWidget,
    );
    expect(find.text('38 out of 100'), findsOneWidget);
    expect(find.text('4 participants'), findsOneWidget);
    for (final label in ['25%', '50%', '75%', '100%']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.ensureVisible(find.text('Join'));
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    expect(find.text('You joined this goal'), findsOneWidget);
    expect(find.text('5 participants'), findsOneWidget);
    expect(find.text('Create'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    vm.dispose();
  });

  testWidgets(
    'administrator creates from topic modal and is enrolled automatically',
    (tester) async {
      final api = _Goals()..current = _panel(canCreate: true);
      final vm = _vm(api);
      await vm.refresh();
      vm.toggleExpanded();
      await _mount(tester, vm);
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Create community goal'), findsOneWidget);
      expect(
        find.textContaining('10 members × 10 = 100 Quests'),
        findsOneWidget,
      );
      await tester.tap(find.text('Energy'));
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Create'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(api.createdTopic, CommunityGoalTopic.energy);
      expect(find.text('You joined this goal'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      vm.dispose();
    },
  );

  testWidgets('local panel hides create and another enrollment hides join', (
    tester,
  ) async {
    final api = _Goals()..current = _panel(canCreate: true);
    final vm = _vm(api, isTopic: false);
    await vm.refresh();
    vm.toggleExpanded();
    await _mount(tester, vm);
    expect(find.text('Create'), findsNothing);
    api.current = _panel(goal: _goal(), otherActive: true);
    await vm.refresh();
    await tester.pumpAndSettle();
    expect(
      find.text('You already participate in another active goal.'),
      findsOneWidget,
    );
    expect(find.text('Join'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    vm.dispose();
  });
}

Future<void> _mount(WidgetTester tester, CommunityGoalViewModel vm) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CommunityGoalCard(viewModel: vm),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

CommunityGoalViewModel _vm(_Goals api, {bool isTopic = true}) =>
    CommunityGoalViewModel(
      communityId: 7,
      isTopicCommunity: isTopic,
      getPanel: GetCommunityGoalPanelUseCase(repository: api),
      createGoal: CreateCommunityGoalUseCase(repository: api),
      joinGoal: JoinCommunityGoalUseCase(repository: api),
    );

CommunityGoal _goal({int progress = 38, int participants = 4}) => CommunityGoal(
  id: 12,
  communityId: 7,
  topic: 'energy',
  title: 'Complete 100 energy quests',
  progress: progress,
  target: 100,
  participants: participants,
  status: 'active',
);

CommunityGoalPanel _panel({
  CommunityGoal? goal,
  bool canCreate = false,
  bool joined = false,
  bool otherActive = false,
}) => CommunityGoalPanel(
  goal: goal,
  canCreate: canCreate,
  joined: joined,
  otherGoalActive: otherActive,
  memberCount: 10,
  targetPreview: 100,
);

class _Goals implements CommunityGoalRepository {
  CommunityGoalPanel current = _panel();
  int creations = 0;
  int joins = 0;
  CommunityGoalTopic? createdTopic;
  Completer<void>? pendingWrite;
  bool failReadAfterWrite = false;
  List<Future<CommunityGoalPanel>> reads = [];

  @override
  Future<CommunityGoalPanel> getGoalPanel(int communityId) async {
    if (reads.isNotEmpty) return reads.removeAt(0);
    if (failReadAfterWrite && creations > 0) {
      throw StateError('Read unavailable');
    }
    return current;
  }

  @override
  Future<void> createGoal(int communityId, CommunityGoalTopic topic) async {
    creations++;
    createdTopic = topic;
    if (pendingWrite != null) await pendingWrite!.future;
    current = _panel(goal: _goal(progress: 0, participants: 1), joined: true);
  }

  @override
  Future<void> joinGoal(int goalId) async {
    joins++;
    if (pendingWrite != null) await pendingWrite!.future;
    current = _panel(goal: _goal(participants: 5), joined: true);
  }
}

class _Sessions implements SessionRepository {
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'synthetic',
    accountId: 1,
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  );
  @override
  Future<void> saveSession(Session session) async {}
  @override
  Future<void> clearSession() async {}
}

class _PageGoals extends CommunityRepositoryImpl {
  _PageGoals(this.api) : super(sessionRepository: _Sessions());
  final _Goals api;
  @override
  Future<CommunityGoalPanel> getGoalPanel(int communityId) =>
      api.getGoalPanel(communityId);
  @override
  Future<List<EventParticipation>> getEventParticipation({
    int? communityId,
  }) async => [];
  @override
  Future<bool> canCreateTopicCommunity() async => false;
}
