import '../domain/quest.dart';
import '../domain/quest_repository.dart';

class QuestProgressOverview {
  QuestProgressOverview(List<QuestProgressEntry> entries) {
    final pending = entries.where((e) => e.assignment.isPending).toList()
      ..sort((a, b) => b.assignment.id.compareTo(a.assignment.id));
    active = List.unmodifiable(pending.where((e) => e.quest?.type != 'FAMILY'));
    family = List.unmodifiable(pending.where((e) => e.quest?.type == 'FAMILY'));
    final groups = <int, List<QuestProgressEntry>>{};
    for (final entry in entries.where(
      (e) => e.assignment.status == 'COMPLETED',
    )) {
      groups.putIfAbsent(entry.assignment.questId, () => []).add(entry);
    }
    for (final group in groups.values) {
      group.sort(compareQuestCompletions);
    }
    final ordered = groups.values.toList()
      ..sort(
        (a, b) => compareQuestCompletions(a.first, b.first, latestFirst: true),
      );
    history = List.unmodifiable(
      ordered.map((group) {
        final additional = group.skip(1).toList()
          ..sort((a, b) => compareQuestCompletions(a, b, latestFirst: true));
        return List<QuestProgressEntry>.unmodifiable([
          group.first,
          ...additional,
        ]);
      }),
    );
  }
  late final List<QuestProgressEntry> active;
  late final List<QuestProgressEntry> family;
  late final List<List<QuestProgressEntry>> history;
}

int compareQuestCompletions(
  QuestProgressEntry a,
  QuestProgressEntry b, {
  bool latestFirst = false,
}) {
  final aDate = a.assignment.endDate;
  final bDate = b.assignment.endDate;
  if (aDate == null && bDate != null) return 1;
  if (bDate == null && aDate != null) return -1;
  final byDate = aDate?.compareTo(bDate!) ?? 0;
  final order = byDate == 0
      ? a.assignment.id.compareTo(b.assignment.id)
      : byDate;
  return latestFirst ? -order : order;
}

class GetQuestProgressUseCase {
  const GetQuestProgressUseCase({required this.repository});
  final QuestRepository repository;
  Future<QuestProgressOverview> execute() async =>
      QuestProgressOverview(await repository.getProgress());
}
