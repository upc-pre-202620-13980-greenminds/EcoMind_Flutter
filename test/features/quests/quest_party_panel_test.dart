import 'quest_test_dependencies.dart';

import 'dart:async';

import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/features/quests/domain/collaborative_quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/infrastructure/collaborative_quest_repository.dart';
import 'package:ecomind_parents/features/quests/infrastructure/quest_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_page.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_party_panel.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'collaborative_quest_repository_test.dart' show TestSessions, partyJson;

void main() {
  testWidgets(
    'shared start opens assigned activities without creating a solo quest',
    (tester) async {
      final repository = SharedQuest();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuestDetailsPage(
            viewModel: featureModel(repository).details(
              const Quest(
                id: 4,
                title: 'Reciclar juntos',
                description: 'Reciclar',
                theme: 'COLLABORATIVE',
                type: 'COLLABORATIVE',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final inviteButton = find.widgetWithText(PillButton, 'Invitar amigos');
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        tester.getBottomRight(inviteButton).dy,
        closeTo(screenHeight - 28, 1),
      );
      await tester.ensureVisible(find.text('Iniciar misión'));
      await tester.tap(find.text('Iniciar misión'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(repository.collaborative.started, isTrue);
      expect(repository.soloStarts, 0);
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(
        tester
            .widget<CheckboxListTile>(find.byType(CheckboxListTile))
            .onChanged,
        isNotNull,
      );
    },
  );

  Future<void> pump(
    WidgetTester tester,
    FakeParty repository, {
    bool active = false,
    VoidCallback? start,
    VoidCallback? reload,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: QuestPartyPanel(
              questId: 4,
              repository: partyModel(repository),
              details: (
                assignment: active
                    ? const QuestAssignment(
                        id: 30,
                        questId: 4,
                        status: 'IN_PROGRESS',
                        collaborativeSessionId: 10,
                      )
                    : null,
                activities: [
                  const QuestActivity(
                    description: 'Reciclar',
                    type: 'CHECKBOX',
                    assignmentId: null,
                    isComplete: false,
                    minCharacters: 1,
                  ),
                ],
              ),
              onReload: () async {
                reload?.call();
              },
              onStart: () async {
                start?.call();
              },
              showActions: true,
              enabled: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'a member waits for the organizer and can leave only after confirmation',
    (tester) async {
      final repository = FakeParty(owner: false);
      await pump(tester, repository);
      expect(
        tester
            .widget<PillButton>(
              find.widgetWithText(PillButton, 'Iniciar misión'),
            )
            .enabled,
        isFalse,
      );
      expect(
        find.text('El organizador debe iniciar la sesión.'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Abandonar sesión'));
      await tester.tap(find.text('Abandonar sesión'));
      await tester.pumpAndSettle();
      expect(repository.left, isFalse);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(repository.left, isTrue);
    },
  );

  testWidgets(
    'active assignments block accepting another invitation but allow declining',
    (tester) async {
      final repository = FakeParty()..received = true;
      await pump(tester, repository, active: true);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Aceptar'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Rechazar'))
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets(
    'starting with pending invitations requires confirmation and starts the shared session',
    (tester) async {
      final repository = FakeParty();
      var executed = false;
      await pump(tester, repository, start: () => executed = true);
      await tester.ensureVisible(find.text('Iniciar misión'));
      await tester.tap(find.text('Iniciar misión'));
      await tester.pumpAndSettle();
      expect(repository.started, isFalse);
      expect(executed, isFalse);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(repository.started, isTrue);
      expect(executed, isTrue);
    },
  );

  testWidgets('failed mutations retain the session and can be refreshed', (
    tester,
  ) async {
    final repository = FakeParty()..fail = true;
    await pump(tester, repository);
    await tester.tap(find.text('Participantes'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cancelar sesión'));
    await tester.tap(find.text('Cancelar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(
      find.text('No se pudo actualizar la sesión. Vuelve a intentarlo.'),
      findsOneWidget,
    );
    expect(find.text('Participantes'), findsOneWidget);
    repository.fail = false;
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(
      find.text('No se pudo actualizar la sesión. Vuelve a intentarlo.'),
      findsNothing,
    );
  });

  testWidgets(
    'inviting opens a separate page and updates members without reloading activities',
    (tester) async {
      final repository = FakeParty();
      var reloads = 0;
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pump(tester, repository, reload: () => reloads++, textScale: 1.5);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('Reintentar'), findsNothing);
      await tester.tap(find.text('Invitar amigos'));
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Amigo disponible'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Invitado'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, 'No disponible'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Invitar'));
      await tester.pumpAndSettle();
      expect(repository.invited, isTrue);
      expect(reloads, 0);
      expect(find.text('Invitado'), findsNWidgets(2));
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Participantes'), findsOneWidget);
    },
  );

  testWidgets('slow avatars do not block actions or keep a loading spinner', (
    tester,
  ) async {
    final repository = FakeParty()
      ..pendingPeople = Completer<Map<int, QuestPerson>>();
    await pump(tester, repository);
    expect(
      tester
          .widget<PillButton>(find.widgetWithText(PillButton, 'Iniciar misión'))
          .enabled,
      isTrue,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    repository.pendingPeople!.complete({});
    await tester.pumpAndSettle();
  });
}

class FakeParty extends CollaborativeQuestRepository {
  FakeParty({this.owner = true}) : super(sessionRepository: TestSessions());
  final bool owner;
  bool received = false;
  bool left = false;
  bool started = false;
  bool fail = false;
  bool invited = false;
  Completer<Map<int, QuestPerson>>? pendingPeople;
  @override
  Future<QuestParty> state(int questId, {int? sessionId}) async {
    final data = partyJson(owner: owner, enrolled: !left, started: started);
    if (invited) {
      (data['members'] as List).add({
        'id': 24,
        'userId': 4,
        'role': 'MEMBER',
        'status': 'PENDING',
      });
    }
    return QuestParty.fromJson(data);
  }

  @override
  Future<List<QuestInvitation>> invitations() async => received
      ? [
          QuestInvitation.fromJson({
            'memberId': 42,
            'questId': 4,
            'questTitle': 'Reciclar',
            'organizerUserId': 9,
          }),
        ]
      : [];
  @override
  Future<Map<int, QuestPerson>> people(Set<int> ids) async =>
      pendingPeople?.future ??
      Future.value({
        for (final id in ids) id: QuestPerson(id, name: 'Persona $id'),
      });
  @override
  Future<List<QuestPerson>> friends() async => const [
    QuestPerson(2, name: 'Ya invitado'),
    QuestPerson(3, name: 'Ocupado'),
    QuestPerson(4, name: 'Amigo disponible'),
  ];
  @override
  Future<void> invite(int sessionId, int userId) async {
    invited = true;
  }

  @override
  Future<void> leave(int memberId) async {
    left = true;
  }

  @override
  Future<void> start(int sessionId) async {
    started = true;
  }

  @override
  Future<void> cancel(int sessionId) async {
    if (fail) throw StateError('Connection');
  }
}

class SharedQuest extends QuestRepository {
  SharedQuest() : super(sessionRepository: TestSessions());
  @override
  FakeParty get collaborative => _collaborative;
  final FakeParty _collaborative = FakeParty();
  int soloStarts = 0;
  @override
  Future<QuestAssignment> start(int questId) async {
    soloStarts++;
    throw StateError('A shared session must use its assigned quest');
  }

  @override
  Future<QuestDetails> getDetails(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
    int? expectedSessionId,
  }) async => (
    assignment: collaborative.started
        ? const QuestAssignment(
            id: 30,
            questId: 4,
            status: 'IN_PROGRESS',
            collaborativeSessionId: 10,
          )
        : null,
    activities: [
      QuestActivity(
        description: 'Clasificar residuos',
        type: 'CHECKBOX',
        assignmentId: collaborative.started ? 70 : null,
        isComplete: false,
        minCharacters: 1,
      ),
    ],
  );
}
