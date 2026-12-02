import 'quest_test_dependencies.dart';

import 'dart:async';

import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_builder_page.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_started_page.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_widgets.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_detail_page.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plans_page.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'family_plan_fakes.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    Widget page, {
    double scale = 1,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: page,
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  testWidgets(
    'adding is immediate, keeps card positions and serializes rapid taps',
    (tester) async {
      final quests = PlanTestQuests();
      await open(
        tester,
        FamilyPlanBuilderPage(repository: featureModel(quests)),
      );
      final before = tester.getTopLeft(find.text('Apagar luces'));
      quests.familyPlans.updateGate = Completer<void>();
      await tester.tap(find.text('Agregar').first);
      await tester.pump();
      expect(tester.getTopLeft(find.text('Apagar luces')), before);
      expect(
        tester.widget<FamilyQuestCard>(find.byKey(const ValueKey(10))).added,
        isTrue,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey(10)),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Agregar'));
      await tester.pump();
      expect(
        tester.widget<FamilyQuestCard>(find.byKey(const ValueKey(11))).added,
        isTrue,
      );
      expect(quests.familyPlans.writes, [
        [10],
      ]);
      quests.familyPlans.updateGate!.complete();
      await tester.pumpAndSettle();
      expect(quests.familyPlans.writes, [
        [10],
        [10, 11],
      ]);
      expect(quests.familyPlans.plan!.items.map((i) => i.questId), [10, 11]);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.getTopLeft(find.text('Apagar luces')), before);
    },
  );

  testWidgets(
    'moving and removing animate locally while saving in the background',
    (tester) async {
      final quests = PlanTestQuests();
      await quests.familyPlans.ensureDraft();
      await quests.familyPlans.update(8, [10, 11]);
      await open(
        tester,
        FamilyPlanBuilderPage(repository: featureModel(quests)),
      );
      await tester.tap(find.text('Gestionar plan'));
      await tester.pumpAndSettle();
      quests.familyPlans.updateGate = Completer<void>();
      await tester.tap(find.byTooltip('Bajar misión').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(
        tester
            .widgetList<SizeTransition>(find.byType(SizeTransition))
            .any((w) => w.sizeFactor.value > 0 && w.sizeFactor.value < 1),
        isTrue,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      quests.familyPlans.updateGate!.complete();
      await tester.pumpAndSettle();
      expect(quests.familyPlans.plan!.items.map((i) => i.questId), [11, 10]);
      await tester.tap(find.byTooltip('Quitar').first);
      await tester.pumpAndSettle();
      expect(quests.familyPlans.plan!.items.single.questId, 10);
    },
  );

  testWidgets(
    'a failed optimistic add returns to the saved selection without moving cards',
    (tester) async {
      final quests = PlanTestQuests();
      await open(
        tester,
        FamilyPlanBuilderPage(repository: featureModel(quests)),
      );
      final before = tester.getTopLeft(find.text('Apagar luces'));
      quests.familyPlans.updateGate = Completer<void>();
      quests.familyPlans.fail = true;
      await tester.tap(find.text('Agregar').first);
      await tester.pump();
      expect(
        tester.widget<FamilyQuestCard>(find.byKey(const ValueKey(10))).added,
        isTrue,
      );
      quests.familyPlans.updateGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Agregada'), findsNothing);
      expect(quests.familyPlans.plan!.items, isEmpty);
      expect(tester.getTopLeft(find.text('Apagar luces')), before);
    },
  );

  testWidgets('select, reorder, save and activate a family plan', (
    tester,
  ) async {
    final quests = PlanTestQuests();
    await open(tester, FamilyPlanBuilderPage(repository: featureModel(quests)));
    expect(quests.familyPlans.creations, 1);
    expect(
      tester
          .widget<PillButton>(find.widgetWithText(PillButton, 'Iniciar'))
          .enabled,
      isFalse,
    );
    await tester.tap(find.text('Agregar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    expect(quests.familyPlans.plan!.items.map((i) => i.questId), [10, 11]);
    await tester.tap(find.text('Gestionar plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bajar misión').first);
    await tester.pumpAndSettle();
    expect(quests.familyPlans.plan!.items.map((i) => i.questId), [11, 10]);
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Plan guardado.'), findsOneWidget);
    await tester.tap(find.text('Iniciar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('¡Reto familiar iniciado!'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/quests/img_quest_started.png',
      ),
      findsOneWidget,
    );
    expect(find.byType(FamilyPlanDetailPage), findsNothing);
    await tester.pumpAndSettle();
    expect(quests.familyPlans.plan!.status, 'ACTIVE');
    expect(find.text('Activo'), findsOneWidget);
    expect(find.text('0 de 2 misiones completadas'), findsOneWidget);
    expect(find.text('Ver actividades'), findsWidgets);
    expect(find.byType(LinearProgressIndicator), findsWidgets);
  });

  testWidgets(
    'family activities update the plan and never finish an individual assignment',
    (tester) async {
      final quests = PlanTestQuests();
      await quests.familyPlans.ensureDraft();
      await quests.familyPlans.update(8, [10]);
      await quests.familyPlans.activate(8);
      await open(
        tester,
        FamilyPlanDetailPage(repository: featureModel(quests), planId: 8),
      );
      await tester.tap(find.text('Ver actividades'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      expect(quests.familyPlans.checks, 1);
      expect(quests.individualCompletions, 0);
      await tester.tap(find.text('Volver al plan'));
      await tester.pumpAndSettle();
      expect(find.text('1 de 1 misiones completadas'), findsOneWidget);
      await tester.tap(find.text('Completar plan'));
      await tester.pumpAndSettle();
      expect(quests.familyPlans.completed, isTrue);
      expect(find.text('¡Plan completado!'), findsOneWidget);
    },
  );

  testWidgets(
    'back skips the started animation and cancels its automatic transition',
    (tester) async {
      final quests = PlanTestQuests();
      await quests.familyPlans.ensureDraft();
      await quests.familyPlans.update(8, [10]);
      await quests.familyPlans.activate(8);
      await open(
        tester,
        FamilyPlanStartedPage(repository: featureModel(quests), planId: 8),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('¡Reto familiar iniciado!'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(FamilyPlanDetailPage), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(FamilyPlanDetailPage), findsOneWidget);
      expect(find.byType(FamilyPlanStartedPage), findsNothing);
      expect(quests.familyPlans.detailLoads, 1);
    },
  );

  testWidgets('returning to a recently loaded draft reuses its data', (
    tester,
  ) async {
    final quests = PlanTestQuests();
    await open(tester, FamilyPlanBuilderPage(repository: featureModel(quests)));
    expect(quests.familyPlans.detailLoads, 1);
    await tester.tap(find.text('Cargar'));
    await tester.pumpAndSettle();
    expect(quests.familyPlans.overviewLoads, 1);
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(quests.familyPlans.detailLoads, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
    'refreshing a loaded plan keeps its cards in place while fetching',
    (tester) async {
      final quests = PlanTestQuests();
      await quests.familyPlans.ensureDraft();
      await quests.familyPlans.update(8, [10]);
      await quests.familyPlans.activate(8);
      await open(
        tester,
        FamilyPlanDetailPage(repository: featureModel(quests), planId: 8),
      );
      final position = tester.getTopLeft(find.text('Ahorrar agua'));
      quests.familyPlans.detailsGate = Completer<void>();
      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      final pending = refresh.onRefresh();
      await tester.pump();
      expect(quests.familyPlans.detailLoads, 2);
      expect(tester.getTopLeft(find.text('Ahorrar agua')), position);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      quests.familyPlans.detailsGate!.complete();
      await pending;
      await tester.pumpAndSettle();
    },
  );

  testWidgets('a completed plan is read only', (tester) async {
    final quests = PlanTestQuests();
    quests.familyPlans.plan = const FamilyPlan(
      id: 8,
      familyId: 5,
      ownerId: 1,
      status: 'COMPLETED',
      progress: 100,
      items: [
        FamilyPlanItem(id: 110, questId: 10, sessionId: 1010, progress: 100),
      ],
    );
    await open(
      tester,
      FamilyPlanDetailPage(repository: featureModel(quests), planId: 8),
    );
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    await tester.tap(find.text('Ver actividades'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).onChanged,
      isNull,
    );
    expect(find.text('Reiniciar reto'), findsNothing);
  });

  testWidgets('deleting an active plan requires confirmation', (tester) async {
    final quests = PlanTestQuests();
    await quests.familyPlans.ensureDraft();
    await quests.familyPlans.update(8, [10]);
    await quests.familyPlans.activate(8);
    await open(tester, FamilyPlansPage(repository: featureModel(quests)));
    await tester.tap(find.text('Cargar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cancelar plan'));
    await tester.pumpAndSettle();
    expect(quests.familyPlans.deleted, isFalse);
    await tester.tap(find.text('Sí'));
    await tester.pumpAndSettle();
    expect(quests.familyPlans.deleted, isTrue);
    expect(find.text('Todavía no hay planes familiares.'), findsOneWidget);
  });

  testWidgets('saved drafts can be deleted from the plan list', (tester) async {
    final quests = PlanTestQuests();
    await quests.familyPlans.ensureDraft();
    await open(tester, FamilyPlansPage(repository: featureModel(quests)));
    await tester.tap(find.byTooltip('Eliminar plan'));
    await tester.pumpAndSettle();
    expect(quests.familyPlans.deleted, isFalse);
    await tester.tap(find.text('Sí'));
    await tester.pumpAndSettle();
    expect(quests.familyPlans.deleted, isTrue);
    expect(find.text('Todavía no hay planes familiares.'), findsOneWidget);
  });

  testWidgets('no family blocks draft creation and explains the requirement', (
    tester,
  ) async {
    final quests = PlanTestQuests();
    quests.familyPlans.member = null;
    await open(tester, FamilyPlanBuilderPage(repository: featureModel(quests)));
    expect(quests.familyPlans.creations, 0);
    expect(
      find.text(
        'Únete a una familia o crea una desde la pestaña Familia para acceder a sus planes.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<PillButton>(find.widgetWithText(PillButton, 'Iniciar'))
          .enabled,
      isFalse,
    );
  });

  testWidgets('draft selection remains visible after a failed save', (
    tester,
  ) async {
    final quests = PlanTestQuests();
    await open(tester, FamilyPlanBuilderPage(repository: featureModel(quests)));
    await tester.tap(find.text('Agregar').first);
    await tester.pumpAndSettle();
    quests.familyPlans.fail = true;
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gestionar plan'));
    await tester.pumpAndSettle();
    expect(find.text('Misiones seleccionadas: 1'), findsOneWidget);
    expect(quests.familyPlans.plan!.items.single.questId, 10);
  });

  testWidgets('builder fits a narrow display with enlarged text', (
    tester,
  ) async {
    await open(
      tester,
      FamilyPlanBuilderPage(repository: featureModel(PlanTestQuests())),
      scale: 1.5,
    );
    await tester.tap(find.text('Gestionar plan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Agrega al menos una misión para activar el plan.'),
      findsOneWidget,
    );
  });
}
