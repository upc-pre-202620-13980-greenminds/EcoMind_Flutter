import 'dart:async';

import 'package:ecomind_parents/features/quests/application/get_quest_progress_use_case.dart';

import 'package:ecomind_parents/features/quests/application/search_quests_use_case.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest_exception.dart';
import 'package:ecomind_parents/features/quests/domain/quest_filters.dart';
import 'package:ecomind_parents/features/quests/domain/quest_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_state.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_search_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'quest_test_dependencies.dart';

const quest = Quest(
  id: 2,
  title: 'Agua',
  description: '',
  theme: 'CHECKBOX',
  type: 'ACTIVITIES',
);

void main() {
  test('history shows the first completion and orders additional attempts newest first', () {
    final overview = QuestProgressOverview([
      for (final day in [3, 1, 2])
        (
          quest: quest,
          assignment: QuestAssignment(
            id: day,
            questId: quest.id,
            status: 'COMPLETED',
            endDate: DateTime(2026, 11, day),
          ),
        ),
    ]);
    expect(overview.history.single.map((e) => e.assignment.id), [1, 3, 2]);
  });
  test('a late search response cannot overwrite a newer query', () async {
    final old = Completer<List<Quest>>();
    final repository = ViewModelQuests()
      ..searchResults = (query) =>
          query == 'old' ? old.future : Future.value([quest]);
    final model = QuestSearchViewModel(
      searchQuests: SearchQuestsUseCase(repository: repository),
    );
    addTearDown(model.dispose);
    model.changeQuery('old', search: false);
    final previous = model.load();
    model.changeQuery('new', search: false);
    await model.load();
    old.complete([]);
    await previous;
    expect(model.state.query, 'new');
    expect(model.state.results.requireData.single, quest);
  });

  testWidgets('search debounces typing and cancels work on disposal', (
    tester,
  ) async {
    final repository = ViewModelQuests();
    final model = QuestSearchViewModel(
      searchQuests: SearchQuestsUseCase(repository: repository),
    );
    model.changeQuery('a');
    await tester.pump(const Duration(milliseconds: 200));
    model.changeQuery('agua');
    await tester.pump(const Duration(milliseconds: 349));
    expect(repository.queries, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(repository.queries, ['agua']);
    model.changeQuery('next');
    model.dispose();
    await tester.pump(const Duration(seconds: 1));
    await model.load();
    expect(repository.queries, ['agua']);
  });

  test('refresh retains home data and exposes a domain error', () async {
    final repository = ViewModelQuests();
    final model = homeModel(repository);
    addTearDown(model.dispose);
    await model.refresh();
    expect(model.recommended.single, quest);
    repository.pendingResults = () async =>
        throw const QuestException(QuestError.connection);
    await model.loadPending();
    expect(model.state.pending.hasData, isTrue);
    expect(model.state.pending.error, QuestError.connection);
    expect(model.state.catalog.requireData.single, quest);
  });

  test(
    'disposing during a request prevents notifications and further requests',
    () async {
      final request = Completer<List<PendingQuest>>();
      final repository = ViewModelQuests()
        ..pendingResults = () => request.future;
      final model = homeModel(repository);
      var changes = 0;
      model.addListener(() => changes++);
      final loading = model.loadPending();
      expect(changes, 1);
      model.dispose();
      request.complete([]);
      await loading;
      await model.loadPending();
      expect(changes, 1);
      expect(repository.pendingRequests, 1);
    },
  );

  test('retrying an unconfirmed start resumes the assignment instead of creating another', () async {
    final repository = ViewModelQuests()..failStart = true;
    final model = detailsModel(repository, quest);
    addTearDown(model.dispose);
    await model.start();
    expect(model.state.error, QuestError.connection);
    await model.start();
    expect(repository.starts, 1);
    expect(model.state.stage, QuestStage.activities);
    expect(model.state.details!.assignment!.id, 3);
  });

  testWidgets('edits made while autosaving remain visible and are saved next', (
    tester,
  ) async {
    final saved = Completer<void>();
    final repository = ViewModelQuests()
      ..started = true
      ..activityType = 'WRITE'
      ..saveGate = saved;
    final model = detailsModel(repository, quest, assignmentId: 3);
    addTearDown(model.dispose);
    await model.initialize();
    final activity = model.state.details!.activities.single;
    model.editAnswer(activity, 'primera respuesta');
    await tester.pump(const Duration(milliseconds: 700));
    expect(repository.answers, ['primera respuesta']);
    model.editAnswer(activity, 'segunda respuesta');
    repository.saveGate = null;
    saved.complete();
    await tester.pump();
    expect(model.answer(activity), 'segunda respuesta');
    await tester.pump(const Duration(milliseconds: 700));
    expect(repository.answers, ['primera respuesta', 'segunda respuesta']);
    expect(
      model.state.details!.activities.single.response,
      'segunda respuesta',
    );
  });

  test('retry reconciles a completion whose response was lost', () async {
    final repository = ViewModelQuests()
      ..started = true
      ..checked = true
      ..failCompletion = true;
    final model = detailsModel(repository, quest, assignmentId: 3);
    addTearDown(model.dispose);
    await model.initialize();
    await model.finish();
    expect(model.state.error, QuestError.connection);
    await model.retry();
    expect(model.state.stage, QuestStage.finished);
    expect(repository.completions, 1);
  });
}

class ViewModelQuests implements QuestRepository {
  Future<List<Quest>> Function(String)? searchResults;
  Future<List<PendingQuest>> Function()? pendingResults;
  final queries = <String>[];
  final answers = <String>[];
  int pendingRequests = 0, starts = 0, completions = 0;
  bool started = false,
      checked = false,
      completed = false,
      failStart = false,
      failCompletion = false;
  String activityType = 'CHECKBOX';
  Completer<void>? saveGate;
  @override
  Future<List<Quest>> search(
    String title, {
    QuestFilters filters = const QuestFilters(),
  }) {
    queries.add(title);
    return searchResults?.call(title) ?? Future.value([quest]);
  }

  @override
  Future<List<PendingQuest>> getPending() {
    pendingRequests++;
    return pendingResults?.call() ?? Future.value([]);
  }

  @override
  Future<List<Quest>> getCatalog() async => [quest];
  QuestAssignment get assignment => QuestAssignment(
    id: 3,
    questId: quest.id,
    status: completed
        ? 'COMPLETED'
        : checked
        ? 'READY_TO_COMPLETE'
        : 'IN_PROGRESS',
    progress: checked ? 100 : 0,
  );
  @override
  Future<QuestDetails> getDetails(
    Quest quest, {
    int? assignmentId,
    QuestAssignment? knownAssignment,
    int? expectedSessionId,
  }) async => (
    assignment: started ? assignment : null,
    activities: [
      QuestActivity(
        description: 'Ahorra agua',
        type: activityType,
        assignmentId: started ? 4 : null,
        isComplete: checked,
        minCharacters: 3,
      ),
    ],
  );
  @override
  Future<QuestAssignment> start(int questId) async {
    starts++;
    started = true;
    if (failStart) throw const QuestException(QuestError.connection);
    return assignment;
  }

  @override
  Future<QuestActivitySubmission> submit(
    int activityId,
    Map<String, Object> value,
  ) async {
    final text = value['text'] as String?;
    if (text != null) answers.add(text);
    await saveGate?.future;
    checked = true;
    return (assignment: assignment, isComplete: true, response: text);
  }

  @override
  Future<void> finish(int assignmentId) async {
    completions++;
    completed = true;
    if (failCompletion) throw const QuestException(QuestError.connection);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
