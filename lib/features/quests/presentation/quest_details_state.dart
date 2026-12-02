import '../domain/quest.dart';
import '../domain/quest_exception.dart';

enum QuestStage { detail, activities, finished }

class QuestDetailsState {
  const QuestDetailsState({
    required this.stage,
    this.details,
    this.isBusy = false,
    this.error,
    this.finishAttempted = false,
    this.pendingCheck,
  });
  final QuestStage stage;
  final QuestDetails? details;
  final bool isBusy;
  final QuestError? error;
  final bool finishAttempted;
  final ({int activityId, bool checked})? pendingCheck;
}
