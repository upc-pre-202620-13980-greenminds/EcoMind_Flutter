import 'package:ecomind_parents/features/community/community_view_model_factory.dart';
import 'package:ecomind_parents/features/community/infrastructure/community_repository_impl.dart';
import 'package:ecomind_parents/features/community/domain/event_participation.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:ecomind_parents/features/community/application/can_create_topic_community_use_case.dart';
import 'package:ecomind_parents/features/community/application/create_topic_community_use_case.dart';
import 'package:ecomind_parents/features/community/application/upload_community_icon_use_case.dart';
import 'package:ecomind_parents/features/community/domain/community.dart';
import 'package:ecomind_parents/features/community/domain/community_goal_repository.dart';
import 'package:ecomind_parents/features/community/domain/community_achievement.dart';
import 'package:ecomind_parents/features/community/domain/community_post.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:ecomind_parents/features/community/domain/community_directory_repository.dart';
import 'package:ecomind_parents/features/community/domain/community_icon.dart';
import 'package:ecomind_parents/features/community/domain/new_topic_community.dart';
import 'package:ecomind_parents/features/community/presentation/create_community/create_community_view_model.dart';
import 'package:ecomind_parents/features/community/presentation/community_home_page.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late _Directory repository;
  late CreateCommunityViewModel viewModel;

  setUp(() {
    repository = _Directory();
    viewModel = CreateCommunityViewModel(
      checkPermission: CanCreateTopicCommunityUseCase(repository: repository),
      createCommunity: CreateTopicCommunityUseCase(repository: repository),
      uploadIcon: UploadCommunityIconUseCase(repository: repository),
    );
  });
  tearDown(() => viewModel.dispose());

  test(
    'leaves using the authenticated membership endpoint and accepts 204',
    () async {
      final remote = CommunityRepositoryImpl(sessionRepository: _Sessions());
      await http.runWithClient(
        () => remote.leave(7),
        () => MockClient((request) async {
          expect(request.method, 'DELETE');
          expect(
            request.url.path,
            '/api/v1/Community/Communities/7/Memberships',
          );
          expect(request.headers['Authorization'], 'Bearer test-token');
          expect(request.body, isEmpty);
          return http.Response('', 204);
        }),
      );
    },
  );

  testWidgets('local membership stays open until leaving succeeds', (
    tester,
  ) async {
    final home = _HomeDirectory(hasLocalCommunity: true);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        home: Scaffold(
          body: CommunityHomePage(
            viewModels: CommunityViewModelFactory(repository: home),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comunidad local'));
    await tester.pumpAndSettle();
    expect(find.text('Eventos'), findsOneWidget);
    expect(find.byTooltip('Volver a comunidades'), findsNothing);
    await tester.tap(find.text('Más comunidades'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comunidad local'));
    await tester.pumpAndSettle();
    expect(find.text('Eventos'), findsOneWidget);
    await tester.tap(find.byTooltip('Opciones de comunidad'));
    await tester.pumpAndSettle();
    expect(find.text('Ver comunidades locales'), findsNothing);
    await tester.tap(find.text('Abandonar comunidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(home.leaves, 0);
    expect(find.text('Eventos'), findsOneWidget);
    home.failLeave = true;
    await tester.tap(find.byTooltip('Opciones de comunidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abandonar comunidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Abandonar'));
    await tester.pumpAndSettle();
    expect(find.text('Eventos'), findsOneWidget);
    home.failLeave = false;
    await tester.tap(find.byTooltip('Opciones de comunidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abandonar comunidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Abandonar'));
    await tester.pumpAndSettle();
    expect(home.leaves, 2);
    expect(find.text('Eventos'), findsNothing);
    expect(find.text('Unirme'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('loads the creator name using the creator account id', () async {
    final remote = CommunityRepositoryImpl(sessionRepository: _Sessions());
    await http.runWithClient(
      () async {
        expect(await remote.getCommunityCreatorName(24), 'Ana Gómez');
      },
      () => MockClient((request) async {
        expect(request.url.path, '/api/v1/user/24');
        expect(request.headers['Authorization'], 'Bearer test-token');
        return http.Response.bytes(utf8.encode('{"name":"Ana Gómez"}'), 200);
      }),
    );
  });

  testWidgets('opens the existing local membership on entry', (tester) async {
    final home = _HomeDirectory(hasLocalCommunity: true);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        home: Scaffold(
          body: CommunityHomePage(
            viewModels: CommunityViewModelFactory(repository: home),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cusco Green Community'), findsOneWidget);
    expect(find.text('Cusco'), findsOneWidget);
    expect(find.text('Eventos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('requires a membership to access the topic directory', (
    tester,
  ) async {
    final home = _HomeDirectory(hasMembership: false);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        home: Scaffold(
          body: CommunityHomePage(
            viewModels: CommunityViewModelFactory(repository: home),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Más comunidades'));
    await tester.pumpAndSettle();
    expect(find.text('+ Crear'), findsNothing);
    expect(home.topicLoads, 0);
  });

  testWidgets('creates from the topic directory and opens the new community', (
    tester,
  ) async {
    final home = _HomeDirectory();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        home: Scaffold(
          body: CommunityHomePage(
            viewModels: CommunityViewModelFactory(repository: home),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Más comunidades'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Crear'));
    await tester.pumpAndSettle();
    expect(find.text('Nueva comunidad'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Cancelar'));
    await tester.tap(find.widgetWithText(FilledButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(home.creations, 0);
    expect(find.text('Nueva comunidad'), findsNothing);
    await tester.tap(find.text('+ Crear'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Agua');
    await tester.enterText(fields.at(2), 'Ahorro');
    await tester.enterText(fields.at(3), '10');
    await tester.ensureVisible(find.widgetWithText(FilledButton, '+ Crear'));
    await tester.tap(find.widgetWithText(FilledButton, '+ Crear'));
    await tester.pumpAndSettle();
    expect(find.text('Agua'), findsNWidgets(2));
    expect(
      find.text('Comunidad creada. Ya eres su administrador.'),
      findsOneWidget,
    );
    expect(home.creations, 1);
    expect(home.joins, 0);
    await tester.tap(find.text('Premios'));
    await tester.pumpAndSettle();
    expect(find.text('Comunidad creada'), findsOneWidget);
    await tester.tap(find.text('Noticias'));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenidos a la comunidad'), findsOneWidget);
    await tester.tap(find.text('Eventos'));
    await tester.pumpAndSettle();
    expect(find.text('No hay eventos para mostrar.'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver a comunidades'));
    await tester.pumpAndSettle();
    expect(find.text('Eventos'), findsNothing);
    expect(find.text('Entrar'), findsOneWidget);
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Opciones de comunidad'));
    await tester.pumpAndSettle();
    expect(find.text('Ver comunidades temáticas'), findsNothing);
    await tester.tap(find.text('Abandonar comunidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Abandonar'));
    await tester.pumpAndSettle();
    expect(home.leaves, 1);
    expect(find.text('Eventos'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('requires parent permission before any creation', () async {
    repository.allowed = false;
    await viewModel.refreshPermission();
    viewModel.change(name: 'Agua', topic: 'Agua', limit: '10');
    await viewModel.submit();
    expect(repository.requests, isEmpty);
    expect(viewModel.state.canCreate, isFalse);
  });

  test(
    'rejects blank required fields and invalid Java integer limits',
    () async {
      await viewModel.refreshPermission();
      for (final limit in ['', '0', '-1', '2147483648']) {
        viewModel.change(name: 'Agua', topic: 'Agua', limit: limit);
        await viewModel.submit();
        expect(viewModel.state.error, isA<FormatException>());
      }
      viewModel.change(name: '  ', limit: '1');
      await viewModel.submit();
      expect(repository.requests, isEmpty);
    },
  );

  test(
    'trims text, permits absent icon and description, accepts one member',
    () async {
      await viewModel.refreshPermission();
      viewModel.change(
        name: ' Agua ',
        topic: ' Ahorro ',
        description: '  ',
        limit: '1',
      );
      await viewModel.submit();
      final request = repository.requests.single;
      expect(request.name, 'Agua');
      expect(request.topic, 'Ahorro');
      expect(request.description, isNull);
      expect(request.iconUrl, isNull);
      expect(viewModel.state.createdCommunity?.id, 7);
    },
  );

  test(
    'blocks duplicate submits and reuses the uploaded icon after create fails',
    () async {
      await viewModel.refreshPermission();
      viewModel.change(name: 'Agua', topic: 'Agua', limit: '10');
      viewModel.selectIcon(
        CommunityIcon(Uint8List.fromList([255, 216, 255, 217])),
      );
      repository.pending = Completer<Community>();
      final first = viewModel.submit();
      await Future<void>.delayed(Duration.zero);
      await viewModel.submit();
      viewModel.change(name: 'Cambio durante envío');
      expect(repository.requests, hasLength(1));
      expect(viewModel.state.name, 'Agua');
      repository.pending!.completeError(StateError('Creation failed'));
      await first;
      expect(viewModel.state.error, isNotNull);
      repository.pending = null;
      await viewModel.submit();
      expect(repository.uploads, 1);
      expect(repository.requests, hasLength(2));
      expect(repository.requests.last.iconUrl, 'https://example.test/icon.jpg');
      expect(viewModel.state.createdCommunity?.id, 7);
    },
  );

  test('rejects unsupported and oversized images before upload', () {
    expect(
      () => CommunityIcon(Uint8List.fromList([71, 73, 70])),
      throwsFormatException,
    );
    expect(
      () => CommunityIcon(Uint8List(CommunityIcon.maxBytes + 1)),
      throwsFormatException,
    );
  });

  test(
    'uses authenticated topic contract and maps nullable local fields',
    () async {
      final remote = CommunityRepositoryImpl(sessionRepository: _Sessions());
      await http.runWithClient(
        () async {
          expect(await remote.canCreateTopicCommunity(), isTrue);
          final result = await CreateTopicCommunityUseCase(repository: remote)
              .execute(
                const NewTopicCommunity(
                  name: ' Agua ',
                  topic: ' Ahorro ',
                  memberLimit: 1,
                ),
              );
          expect(result.isTopic, isTrue);
          expect(result.locality, isEmpty);
          expect(result.memberLimit, 1);
          expect(result.createdBy, 9);
        },
        () => MockClient((request) async {
          expect(request.headers['Authorization'], 'Bearer test-token');
          if (request.method == 'GET') {
            expect(request.url.path, '/api/v1/user/9');
            return http.Response('{"socialRole":"PARENT"}', 200);
          }
          expect(request.url.path, '/api/v1/Community/Communities/Topics');
          expect(jsonDecode(request.body), {
            'name': 'Agua',
            'topic': 'Ahorro',
            'description': null,
            'member_limit': 1,
            'icon_url': null,
          });
          return http.Response(
            jsonEncode({
              'id': 7,
              'name': 'Agua',
              'type': 'TOPIC',
              'topic': 'Ahorro',
              'member_limit': 1,
              'created_by': 9,
            }),
            201,
          );
        }),
      );
    },
  );
}

const _community = Community(
  id: 7,
  name: 'Agua',
  description: '',
  locality: '',
  type: 'TOPIC',
  topic: 'Agua',
);

class _Directory implements CommunityDirectoryRepository {
  bool allowed = true;
  int uploads = 0;
  final requests = <NewTopicCommunity>[];
  Completer<Community>? pending;

  @override
  Future<bool> canCreateTopicCommunity() async => allowed;

  @override
  Future<Community> createTopicCommunity(NewTopicCommunity community) async {
    requests.add(community);
    return pending == null ? _community : await pending!.future;
  }

  @override
  Future<String> uploadCommunityIcon(CommunityIcon icon) async {
    uploads++;
    return 'https://example.test/icon.jpg';
  }

  @override
  Future<CommunityDirectory> getTopicDirectory() async =>
      (communities: [_community], membershipIds: {7});
}

class _Sessions implements SessionRepository {
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'test-token',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
    accountId: 9,
  );

  @override
  Future<void> saveSession(Session session) async {}

  @override
  Future<void> clearSession() async {}
}

class _HomeDirectory extends CommunityRepositoryImpl {
  _HomeDirectory({this.hasMembership = true, this.hasLocalCommunity = false})
    : super(sessionRepository: _Sessions());

  final bool hasMembership;
  final bool hasLocalCommunity;
  int topicLoads = 0;
  int creations = 0;
  int joins = 0;
  int leaves = 0;
  bool failLeave = false;
  bool leftLocal = false;
  bool leftTopic = false;

  @override
  Future<CommunityDirectory> getDirectory(String locality) async => (
    communities: hasLocalCommunity
        ? [
            const Community(
              id: 1,
              name: 'Cusco Green Community',
              description: '',
              locality: 'Cusco',
            ),
          ]
        : <Community>[],
    membershipIds: hasMembership && !leftLocal ? {1} : <int>{},
  );

  @override
  Future<CommunityDirectory> getTopicDirectory() async {
    topicLoads++;
    return (
      communities: creations > 0 ? [_community] : <Community>[],
      membershipIds: {
        if (hasMembership && !leftLocal) 1,
        if (creations > 0 && !leftTopic) 7,
      },
    );
  }

  @override
  Future<bool> canCreateTopicCommunity() async => true;

  @override
  Future<Community> createTopicCommunity(NewTopicCommunity community) async {
    creations++;
    return _community;
  }

  @override
  Future<void> join(int communityId) async {
    joins++;
  }

  @override
  Future<void> leave(int communityId) async {
    leaves++;
    if (failLeave) throw StateError('Leave failed');
    if (communityId == 1) leftLocal = true;
    if (communityId == 7) leftTopic = true;
  }

  @override
  Future<List<EventParticipation>> getEventParticipation({
    int? communityId,
  }) async => [];

  @override
  Future<CommunityGoal?> getGoal(int communityId) async => null;

  @override
  Future<CommunityGoalPanel> getGoalPanel(int communityId) async =>
      const CommunityGoalPanel(
        goal: null,
        canCreate: false,
        joined: false,
        otherGoalActive: false,
        memberCount: 1,
        targetPreview: 10,
      );

  @override
  Future<List<CommunityAchievement>> getAchievements(int communityId) async => [
    const CommunityAchievement(id: 1, title: 'Comunidad creada'),
  ];

  @override
  Future<List<CommunityPost>> getPosts(int communityId) async => [
    const CommunityPost(id: 1, content: 'Bienvenidos a la comunidad', likes: 0),
  ];
}
