import '../domain/family_plan.dart';
import 'quest_feature_view_model.dart';
import 'quest_failure.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../application/get_quest_details_use_case.dart';
import '../application/start_quest_use_case.dart';
import '../application/submit_quest_activity_use_case.dart';
import '../application/complete_quest_use_case.dart';
import '../domain/quest.dart';
import '../domain/quest_exception.dart';
import 'quest_details_state.dart';
import 'quest_load_state.dart';

class QuestDetailsViewModel extends ChangeNotifier {
  QuestDetailsViewModel({
    required this.quest,
    this.initialAssignmentId,
    this.familyPlanId,
    this.familyPlanItemId,
    this.feature,
    required this.getDetails,
    required this.startQuest,
    required this.submitActivity,
    required this.completeQuest,
  }) {
    _assignmentId = initialAssignmentId;
    _stage =
        (initialAssignmentId == null && familyPlanId == null) ||
            quest.type == 'MINIGAME'
        ? QuestStage.detail
        : QuestStage.activities;
  }
  final QuestFeatureViewModel? feature;
  final int? familyPlanId, familyPlanItemId;
  FamilyPlanExecution? _familyExecution;
  FamilyPlanExecution? get familyExecution => _familyExecution;
  Object? get failure => _failure;
  final Quest quest;
  final int? initialAssignmentId;
  final GetQuestDetailsUseCase getDetails;
  final StartQuestUseCase startQuest;
  final SubmitQuestActivityUseCase submitActivity;
  final CompleteQuestUseCase completeQuest;
  int? _assignmentId;
  late QuestStage _stage;
  QuestDetails? _details;
  bool _busy = false,
      _error = false,
      _finishAttempted = false,
      _disposed = false;
  Object? _failure;
  ({int activityId, bool checked})? _pendingCheck;
  final _drafts = <int, String>{};
  Timer? _autosave;
  Timer? _syncRefresh;
  bool get isActive => !_disposed;
  QuestDetailsState get state => QuestDetailsState(
    stage: _stage,
    details: _details,
    isBusy: _busy,
    error: _error
        ? (_failure == null ? QuestError.unknown : questErrorFor(_failure!))
        : null,
    finishAttempted: _finishAttempted,
    pendingCheck: _pendingCheck,
  );
  void _update(VoidCallback action) {
    if (_disposed) return;
    action();
    notifyListeners();
  }

  Future<void> initialize() async {
    if (quest.type != 'MINIGAME' &&
        (initialAssignmentId != null ||
            familyPlanId != null ||
            quest.type == 'COLLABORATIVE')) {
      await _run(_load);
    }
  }

  Future<void> refresh({bool force = false}) =>
      _run(() => _load(refresh: force));
  Future<void> reloadParty() async {
    _assignmentId = null;
    await _load();
    _assignmentId = _details?.assignment?.id;
  }

  Future<void> start() => _start();
  Future<void> retry() => _retry();
  void showSavedActivities() => _update(() => _stage = QuestStage.activities);
  Future<void> submit(int id, Map<String, Object> value) => _submit(id, value);
  bool get supportsActivities => _supportsActivities;
  bool get canWrite => _canWrite;
  String answer(QuestActivity activity) => _answer(activity);
  bool validAnswer(QuestActivity activity) => _validAnswer(activity);
  void editAnswer(QuestActivity activity, String value) {
    if (!_canWrite || activity.assignmentId == null) return;
    _update(() => _drafts[activity.assignmentId!] = value);
    _scheduleAutosave();
  }

  bool get hasIncompleteAnswers =>
      _canWrite && _written.any((a) => !_validAnswer(a));
  bool get canFinish =>
      _details?.assignment?.syncStatus != 'PENDING' &&
      _details?.assignment?.syncStatus != 'REJECTED' &&
      (quest.type == 'FAMILY' ||
          _details?.assignment?.status == 'READY_TO_COMPLETE') &&
      (_details?.assignment?.progress ?? 0) >= 100 &&
      _supportsActivities &&
      _details!.activities.every((a) => a.isComplete) &&
      (!_canWrite || !_written.any(_needsSave));
  Future<bool> finish() async {
    if (_busy || _error) return false;
    if (hasIncompleteAnswers) {
      _update(() => _finishAttempted = true);
      return false;
    }
    if (!canFinish) return false;
    if (quest.type == 'FAMILY') return true;
    await _finish(_details!.assignment!);
    return false;
  }

  bool backToDetails() {
    if (familyPlanId != null ||
        _stage != QuestStage.activities ||
        initialAssignmentId != null) {
      return false;
    }
    _autosave?.cancel();
    _update(() => _stage = QuestStage.detail);
    return true;
  }

  @override
  void dispose() {
    _disposed = true;
    _autosave?.cancel();
    _syncRefresh?.cancel();
    super.dispose();
  }

  Future<void> _load({
    QuestAssignment? knownAssignment,
    bool refresh = false,
  }) async {
    if (familyPlanId != null) {
      final execution = await feature!.familyPlans.loadExecution(
        familyPlanId!,
        familyPlanItemId!,
        refresh: refresh,
      );
      if (execution.quest.id != quest.id) {
        throw StateError('Family plan quest mismatch');
      }
      if (isActive) {
        _update(() {
          _familyExecution = execution;
          _details = execution.activities;
          _assignmentId = execution.activities.assignment?.id;
        });
      }
      return;
    }
    final details = await getDetails.execute(
      quest,
      assignmentId: _assignmentId,
      knownAssignment: knownAssignment,
    );
    if (isActive) {
      _update(() {
        final wasPending = _details?.assignment?.syncStatus == 'PENDING';
        _details = details;
        if (wasPending && details.assignment?.syncStatus == 'CONFIRMED') {
          _stage = QuestStage.finished;
        }
        if (quest.type == 'COLLABORATIVE' &&
            details.assignment?.isPending != true) {
          _assignmentId = null;
          _stage = QuestStage.detail;
        }
      });
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || _disposed) return;
    _update(() {
      _busy = true;
      _error = false;
      _failure = null;
    });
    try {
      await action();
    } catch (error) {
      reportQuestFailure('load or execute quest ${quest.id}', error);
      if (isActive) {
        _update(() {
          _error = true;
          _failure = error;
        });
      }
    } finally {
      if (isActive) {
        _update(() => _busy = false);
        _scheduleAutosave();
        _syncRefresh?.cancel();
        if (_details?.assignment?.syncStatus == 'PENDING' ||
            _details?.assignment?.syncStatus == 'EDITED') {
          _syncRefresh = Timer(const Duration(seconds: 5), () => refresh());
        }
      }
    }
  }

  Future<void> _start() => _run(() async {
    if (_details == null) await _load();
    if (!isActive) return;
    if (!_supportsActivities) return;
    final previous = _details?.assignment;
    if (previous?.isPending == true) {
      _assignmentId = previous!.id;
      _update(() => _stage = QuestStage.activities);
      return;
    }
    // Re-read the assignment on retry if creating it timed out.
    _update(() => _details = null);
    final assignment = await startQuest.execute(quest.id);
    if (!isActive) return;
    _assignmentId = assignment.id;
    await _load(knownAssignment: assignment);
    if (!isActive) return;
    _drafts.clear();
    _finishAttempted = false;
    _update(() => _stage = QuestStage.activities);
  });

  bool get _canWrite =>
      _stage == QuestStage.activities &&
      _details?.assignment?.syncStatus != 'PENDING' &&
      _details?.assignment?.syncStatus != 'REJECTED' &&
      _details?.assignment?.isPending == true &&
      _details?.assignment?.collaborativeSessionId == null &&
      (quest.type == 'ACTIVITIES' || quest.type == 'DAILY_QUEST');

  String _answer(QuestActivity activity) =>
      _drafts[activity.assignmentId] ?? activity.response ?? '';

  bool _validAnswer(QuestActivity activity) =>
      _answer(activity).trim().runes.length >= activity.minCharacters;

  Iterable<QuestActivity> get _written => (_details?.activities ?? []).where(
    (activity) => activity.type == 'WRITE' && activity.assignmentId != null,
  );

  bool _needsSave(QuestActivity activity) =>
      _drafts.containsKey(activity.assignmentId) &&
      _validAnswer(activity) &&
      _answer(activity).trim() != activity.response;

  void _scheduleAutosave() {
    _autosave?.cancel();
    if (!_canWrite || _busy || _error || !_written.any(_needsSave)) return;
    _autosave = Timer(const Duration(milliseconds: 700), () {
      final activity = _written.firstWhere(_needsSave);
      _submit(activity.assignmentId!, {'text': _answer(activity).trim()});
    });
  }

  Future<void> _submit(int activityId, Map<String, Object> value) =>
      _run(() async {
        final details = _details!;
        final checked = value['checked'];
        if (checked is bool) {
          _update(
            () => _pendingCheck = (activityId: activityId, checked: checked),
          );
        }
        try {
          if (familyPlanId != null) {
            final execution = await feature!.familyPlans.check(
              familyPlanId!,
              familyPlanItemId!,
              activityId,
              value['checked'] == true,
              knownExecution: _familyExecution,
            );
            if (isActive) {
              _update(() {
                _familyExecution = execution;
                _details = execution.activities;
              });
            }
            return;
          }
          final saved = await submitActivity.execute(activityId, value);
          if (!isActive) return;
          _update(() {
            _details = (
              assignment: saved.assignment,
              activities: [
                for (final activity in details.activities)
                  if (activity.assignmentId == activityId)
                    QuestActivity(
                      description: activity.description,
                      type: activity.type,
                      assignmentId: activityId,
                      isComplete: saved.isComplete,
                      minCharacters: activity.minCharacters,
                      response: saved.response,
                    )
                  else
                    activity,
              ],
            );
          });
        } finally {
          if (isActive) _update(() => _pendingCheck = null);
        }
      });

  Future<void> _finish(QuestAssignment assignment) => _run(() async {
    await completeQuest.execute(assignment.id);
    // A locally queued completion is still awaiting server confirmation.
    if (_details?.assignment?.syncStatus != null) {
      _assignmentId = assignment.id;
      await _load();
      if (_details?.assignment?.syncStatus == 'PENDING' ||
          _details?.assignment?.syncStatus == 'REJECTED') {
        return;
      }
    }
    if (isActive) _update(() => _stage = QuestStage.finished);
  });

  Future<void> _retry() => _run(() async {
    await _load();
    if (isActive &&
        _stage == QuestStage.activities &&
        _details?.assignment?.status == 'COMPLETED' &&
        _details?.assignment?.syncStatus != 'PENDING' &&
        _details?.assignment?.id == _assignmentId) {
      _update(() => _stage = QuestStage.finished);
    }
  });

  bool get _supportsActivities {
    final activities = _details?.activities ?? [];
    return activities.isNotEmpty &&
        activities.every(
          (activity) =>
              activity.type == 'CHECKBOX' ||
              (activity.type == 'WRITE' &&
                  (quest.type == 'ACTIVITIES' || quest.type == 'DAILY_QUEST')),
        );
  }
}
