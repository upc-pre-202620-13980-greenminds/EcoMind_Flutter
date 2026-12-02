import 'package:flutter/foundation.dart';

import '../application/get_quest_progress_use_case.dart';
import 'quest_load_state.dart';

class QuestProgressViewModel extends ChangeNotifier {
  QuestProgressViewModel({required this.getProgress});
  final GetQuestProgressUseCase getProgress;
  QuestLoadState<QuestProgressOverview> _state = const QuestLoadState();
  QuestLoadState<QuestProgressOverview> get state => _state;
  bool _disposed = false;
  int _version = 0;
  Future<void> load() async {
    if (_disposed) return;
    final version = ++_version;
    _state = _state.loading();
    if (!_disposed) notifyListeners();
    QuestLoadState<QuestProgressOverview> next;
    try {
      next = QuestLoadState(data: await getProgress.execute());
    } catch (error) {
      next = QuestLoadState(data: _state.data, error: questErrorFor(error));
    }
    if (_disposed || version != _version) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
