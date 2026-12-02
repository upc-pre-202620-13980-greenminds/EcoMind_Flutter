import 'package:ecomind_parents/features/community/domain/event_chat.dart';
import 'package:ecomind_parents/features/community/community_view_model_factory.dart';
import 'package:ecomind_parents/features/community/infrastructure/community_repository_impl.dart';

import 'dart:async';
import 'dart:convert';

import 'package:ecomind_parents/features/community/domain/community.dart';
import 'package:ecomind_parents/features/community/domain/community_goal_repository.dart';
import 'package:ecomind_parents/features/community/domain/community_icon.dart';
import 'package:ecomind_parents/features/community/domain/event_participation.dart';
import 'package:ecomind_parents/features/community/infrastructure/mappers/event_mapper.dart';
import 'package:ecomind_parents/features/community/presentation/event_participation_dialog.dart';
import 'package:ecomind_parents/features/community/presentation/community_event_card.dart';
import 'package:ecomind_parents/features/community/presentation/create_event/create_event_view_model.dart';
import 'package:ecomind_parents/features/community/presentation/local_community_page.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'chat GET cursor is preserved when a POST acknowledgement arrives first',
    () async {
      final api = _ChatRepository();
      final pending = Completer<EventChatPageData>();
      final afterIds = <int>[];
      api.read = (eventId, afterId) {
        afterIds.add(afterId);
        return afterIds.length == 1
            ? pending.future
            : Future.value(_chatPage([]));
      };
      final vm = CommunityViewModelFactory(repository: api).chat(_chatItem());
      addTearDown(vm.dispose);
      final loading = vm.load();
      expect(await vm.send('Hello'), isTrue);
      pending.complete(_chatPage([_chatMessage(10)]));
      await loading;
      await vm.load();
      expect(afterIds, [0, 10]);
      expect(vm.messages.map((message) => message.id), [100, 10]);
    },
  );

  test('closing a chat discards a late message response', () async {
    final api = _ChatRepository();
    final pending = Completer<EventChatPageData>();
    api.read = (_, _) => pending.future;
    final vm = CommunityViewModelFactory(repository: api).chat(_chatItem());
    addTearDown(vm.dispose);
    final loading = vm.load();
    vm.close();
    pending.complete(_chatPage([_chatMessage(10)]));
    await loading;
    expect(vm.closed, isTrue);
    expect(vm.messages, isEmpty);
  });

  test('retrying an unchanged chat draft reuses its client ID', () async {
    final api = _ChatRepository();
    final clientIds = <String>[];
    api.send = (eventId, text, clientId) async {
      clientIds.add(clientId);
      if (clientIds.length == 1) throw StateError('Network unavailable');
      return _chatMessage(100);
    };
    final vm = CommunityViewModelFactory(repository: api).chat(_chatItem());
    addTearDown(vm.dispose);
    expect(await vm.send('Hello'), isFalse);
    expect(await vm.send('Hello'), isTrue);
    expect(clientIds, hasLength(2));
    expect(clientIds.first, clientIds.last);
  });

  for (final asFamily in [false, true]) {
    testWidgets(
      'shows the correct success dialog after registration completes, family=$asFamily',
      (tester) async {
        final api = _Events()..pendingRegistration = Completer<void>();
        var refreshes = 0;
        await _openEventCard(tester, api, () => refreshes++);
        await tester.tap(find.text('Join'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(asFamily ? 'Join as family' : 'Join individually'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Continue'), findsNothing);
        expect(api.registeredFamilyId, asFamily ? 42 : null);
        api.pendingRegistration!.complete();
        await tester.pumpAndSettle();
        expect(
          find.text(
            asFamily
                ? 'Your family joined the community\nevent'
                : 'You joined the community\nevent',
          ),
          findsOneWidget,
        );
        expect(
          find.image(
            AssetImage(
              asFamily
                  ? 'assets/images/join_family.png'
                  : 'assets/images/join_individually.png',
            ),
          ),
          findsOneWidget,
        );
        expect(refreshes, 0);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(refreshes, 1);
        expect(find.text('Continue'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('failed registration never displays a success confirmation', (
    tester,
  ) async {
    final api = _Events()..failRegistration = true;
    await _openEventCard(tester, api, () {});
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join individually'));
    await tester.pumpAndSettle();
    expect(find.text('You joined the community\nevent'), findsNothing);
    expect(find.text('Continue'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final familyId in <int?>[null, 42]) {
    testWidgets(
      'family action stays visible and requires registrable family $familyId',
      (tester) async {
        bool? result;
        final item = participationFromJson({
          ..._participationJson(),
          'family_id': familyId,
          'chat_expires_at': DateTime.now()
              .toUtc()
              .add(const Duration(days: 1))
              .toIso8601String(),
        });
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () async {
                    result = await showDialog<bool>(
                      context: context,
                      builder: (_) => EventParticipationDialog(item: item),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final family = find.widgetWithText(FilledButton, 'Join as family');
        expect(family, findsOneWidget);
        expect(
          tester.widget<FilledButton>(family).onPressed,
          familyId == null ? isNull : isNotNull,
        );
        expect(find.text('Limit: 3/16 participants'), findsOneWidget);
        expect(find.text('Creator: Parent'), findsOneWidget);
        expect(find.textContaining('16:45:00'), findsNothing);
        if (familyId != null) {
          await tester.tap(family);
          await tester.pumpAndSettle();
          expect(result, isTrue);
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  test('Mine is global and retains external family participation', () async {
    final remote = CommunityRepositoryImpl(sessionRepository: _Sessions());
    await http.runWithClient(
      () async {
        final items = await remote.getEventParticipation();
        expect(items.single.joined, isTrue);
        expect(items.single.creator, isFalse);
        expect(items.single.creatorName, 'Parent');
        expect(items.single.communityName, 'Other community');
        expect(items.single.totalCapacity, 16);
        expect(items.single.event.availablePlaces, 13);
      },
      () => MockClient((request) async {
        expect(request.url.path, '/api/v1/Community/Events/Mine');
        expect(request.url.queryParameters, isEmpty);
        expect(request.headers['Authorization'], 'Bearer synthetic');
        return http.Response(jsonEncode([_participationJson()]), 200);
      }),
    );
  });

  test(
    'creation posts total capacity once without a second registration',
    () async {
      final remote = CommunityRepositoryImpl(sessionRepository: _Sessions());
      final requests = <http.Request>[];
      await http.runWithClient(
        () async {
          await remote.createEvent(
            const NewCommunityEvent(
              communityId: 7,
              name: 'Cleanup',
              description: '',
              date: '2027-01-10',
              startTime: '16:45:00',
              location: '',
              latitude: -13.51806,
              longitude: -71.96222,
              capacity: 16,
            ),
          );
          expect(requests, hasLength(1));
          final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
          expect(body['capacity'], 16);
          expect(body.containsKey('user_id'), isFalse);
          expect(body.containsKey('author_id'), isFalse);
          expect(body['start_time'], '16:45:00');
        },
        () => MockClient((request) async {
          requests.add(request);
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/Community/Events');
          return http.Response(jsonEncode(_eventJson()), 201);
        }),
      );
    },
  );

  test('community list uses personalized participation', () async {
    final remote = CommunityRepositoryImpl(sessionRepository: _Sessions());
    await http.runWithClient(
      () => remote.getEventParticipation(communityId: 7),
      () => MockClient((request) async {
        expect(request.url.path, '/api/v1/Community/Events/Participation');
        expect(request.url.queryParameters, {'community_id': '7'});
        return http.Response('[]', 200);
      }),
    );
  });

  test('a child cannot submit a creation', () async {
    final api = _Events()..parent = false;
    final vm = CommunityViewModelFactory(repository: api).createEvent(7);
    addTearDown(vm.dispose);
    await vm.checkPermission();
    await _submit(vm);
    expect(api.creations, 0);
  });

  test('invalid coordinates and capacity cannot reach the API', () async {
    final api = _Events();
    final vm = CommunityViewModelFactory(repository: api).createEvent(7);
    addTearDown(vm.dispose);
    await vm.checkPermission();
    await _submit(vm, latitude: 'NaN');
    expect(vm.validation, EventFormError.coordinates);
    await _submit(vm, capacity: '0');
    expect(vm.validation, EventFormError.capacity);
    expect(api.creations, 0);
  });

  test(
    'double submit is ignored and an uploaded image survives a failed POST',
    () async {
      final api = _Events()..failCreation = true;
      final vm = CommunityViewModelFactory(repository: api).createEvent(7);
      addTearDown(vm.dispose);
      await vm.checkPermission();
      vm.selectImage(
        CommunityIcon(Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10])),
      );
      await _submit(vm);
      expect(vm.error, isNotNull);
      expect(api.uploads, 1);
      api.failCreation = false;
      api.pending = Completer<void>();
      final saving = _submit(vm);
      await _submit(vm);
      expect(api.creations, 2);
      expect(api.uploads, 1);
      api.pending!.complete();
      await saving;
      expect(vm.created, isNotNull);
      expect(api.lastCreated!.imageUrl, 'https://example.test/event.png');
    },
  );

  testWidgets(
    'create form finishes in global My events with the creator registered',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = _Events();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: LocalCommunityPage(
              community: const Community(
                id: 7,
                name: 'Cusco Green Community',
                description: '',
                locality: 'Cusco',
              ),
              viewModels: CommunityViewModelFactory(repository: api),
              onBack: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Create'));
      await tester.pumpAndSettle();
      for (final entry in {
        'Event name': 'Cleanup',
        'Limit': '16',
        'Description': 'Clean a park',
        'Date': '2027-01-10',
        'Time': '16:45',
        'Address': 'Paseo de los Héroes 570',
        'Latitude': '-13.51806',
        'Longitude': '-71.96222',
      }.entries) {
        final field = find.byKey(ValueKey(entry.key));
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        tester.widget<TextField>(field).controller!.text = entry.value;
      }
      final submit = find.widgetWithText(FilledButton, 'Create event');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(api.creations, 1);
      expect(api.queries.last, isNull);
      await tester.ensureVisible(find.text('Cleanup'));
      expect(find.text('Participants: 1 of 16'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Chat'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant({TargetPlatform.windows}),
  );
}

Future<void> _submit(
  CreateEventViewModel vm, {
  String latitude = '-13.51806',
  String capacity = '16',
}) => vm.submit(
  name: 'Cleanup',
  capacity: capacity,
  description: '',
  date: '2027-01-10',
  time: '16:45',
  address: '',
  latitude: latitude,
  longitude: '-71.96222',
);

Map<String, dynamic> _eventJson() => {
  'id': 8,
  'community_id': 99,
  'author_id': 2,
  'name': 'Cleanup',
  'description': '',
  'location': '',
  'date': '2027-01-10',
  'start_time': '16:45:00',
  'capacity': 13,
};

Map<String, dynamic> _participationJson() => {
  'event': _eventJson(),
  'community_name': 'Other community',
  'creator_name': 'Parent',
  'participant_count': 3,
  'total_capacity': 16,
  'joined': true,
  'creator': false,
  'can_cancel_group': false,
  'chat_available': true,
  'chat_expires_at': '2027-01-11T21:45:00Z',
  'registration_id': 10,
  'family_id': null,
};

Future<void> _openEventCard(
  WidgetTester tester,
  _Events api,
  VoidCallback onChanged,
) async {
  final item = participationFromJson({
    ..._participationJson(),
    'joined': false,
    'family_id': 42,
    'chat_expires_at': DateTime.now()
        .toUtc()
        .add(const Duration(days: 1))
        .toIso8601String(),
  });
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CommunityEventCard(
          item: item,
          viewModels: CommunityViewModelFactory(repository: api),
          onChanged: onChanged,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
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

class _Events extends CommunityRepositoryImpl {
  _Events() : super(sessionRepository: _Sessions());
  bool parent = true;
  bool failCreation = false;
  int creations = 0;
  int uploads = 0;
  Completer<void>? pending;
  NewCommunityEvent? lastCreated;
  final queries = <int?>[];
  Completer<void>? pendingRegistration;
  int? registeredFamilyId;
  bool failRegistration = false;

  @override
  Future<void> registerForEvent(int eventId, {int? familyId}) async {
    registeredFamilyId = familyId;
    if (failRegistration) throw StateError('Registration failed');
    if (pendingRegistration != null) await pendingRegistration!.future;
  }

  @override
  Future<bool> canCreateEvents() async => parent;
  @override
  Future<CommunityEvent> createEvent(NewCommunityEvent event) async {
    creations++;
    lastCreated = event;
    if (failCreation) throw StateError('Failed');
    if (pending != null) await pending!.future;
    return const CommunityEvent(
      id: 8,
      name: 'Cleanup',
      description: '',
      location: '',
      availablePlaces: 15,
    );
  }

  @override
  Future<String> uploadEventImage(CommunityIcon image) async {
    uploads++;
    return 'https://example.test/event.png';
  }

  @override
  Future<List<EventParticipation>> getEventParticipation({
    int? communityId,
  }) async {
    queries.add(communityId);
    if (creations == 0) return [];
    return [
      EventParticipation(
        event: const CommunityEvent(
          id: 8,
          name: 'Cleanup',
          description: '',
          location: '',
          availablePlaces: 15,
        ),
        communityName: 'Cusco Green Community',
        participantCount: 1,
        totalCapacity: 16,
        joined: true,
        creator: true,
        canCancelGroup: false,
        chatAvailable: true,
        chatExpiresAt: DateTime.now().toUtc().add(const Duration(days: 1)),
      ),
    ];
  }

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
}

EventParticipation _chatItem() => participationFromJson({
  ..._participationJson(),
  'chat_expires_at': DateTime.now()
      .toUtc()
      .add(const Duration(days: 1))
      .toIso8601String(),
});

EventChatMessage _chatMessage(int id) => EventChatMessage(
  id: id,
  senderName: 'Parent',
  text: 'Hello',
  isMine: true,
  senderId: 1,
);

EventChatPageData _chatPage(List<EventChatMessage> messages) =>
    EventChatPageData(
      authorId: 1,
      expiresAt: DateTime.now().toUtc().add(const Duration(days: 1)),
      messages: messages,
    );

class _ChatRepository extends CommunityRepositoryImpl {
  _ChatRepository() : super(sessionRepository: _Sessions());
  Future<EventChatPageData> Function(int, int) read = (_, _) async =>
      _chatPage([]);
  Future<EventChatMessage> Function(int, String, String) send = (
    _,
    _,
    _,
  ) async => _chatMessage(100);
  @override
  Future<EventChatPageData> getEventMessages(int eventId, int afterId) =>
      read(eventId, afterId);
  @override
  Future<EventChatMessage> sendEventMessage(
    int eventId,
    String text,
    String clientId,
  ) => send(eventId, text, clientId);
}
