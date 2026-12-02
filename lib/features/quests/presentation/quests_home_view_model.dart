import 'quest_feature_view_model.dart';

import 'package:flutter/foundation.dart';

import '../application/get_pending_quests_use_case.dart';
import '../application/get_quest_catalog_use_case.dart';
import '../domain/quest.dart';
import 'quest_load_state.dart';

class QuestsHomeState {
  const QuestsHomeState({
    this.pending = const QuestLoadState(),
    this.catalog = const QuestLoadState(),
  });
  final QuestLoadState<List<PendingQuest>> pending;
  final QuestLoadState<List<Quest>> catalog;
}

class QuestsHomeViewModel extends ChangeNotifier {
  QuestsHomeViewModel({
    required this.getPending,
    required this.getCatalog,
    this.feature,
  });
  final QuestFeatureViewModel? feature;
  final GetPendingQuestsUseCase getPending;
  final GetQuestCatalogUseCase getCatalog;
  QuestsHomeState _state = const QuestsHomeState();
  QuestsHomeState get state => _state;
  List<Quest> get recommended {
    final pendingIds = (_state.pending.data ?? const <PendingQuest>[])
        .map((e) => e.quest.id)
        .toSet();
    return List.unmodifiable(
      (_state.catalog.data ?? const <Quest>[]).where(
        (q) => !pendingIds.contains(q.id),
      ),
    );
  }

  bool _disposed = false;
  int _pendingVersion = 0, _catalogVersion = 0;

  Future<void> refresh() async => Future.wait([loadPending(), loadCatalog()]);
  Future<void> loadPending() async {
    if (_disposed) return;
    final version = ++_pendingVersion;
    _state = QuestsHomeState(
      pending: _state.pending.loading(),
      catalog: _state.catalog,
    );
    _notify();
    QuestLoadState<List<PendingQuest>> pending;
    try {
      pending = QuestLoadState(
        data: List.unmodifiable(await getPending.execute()),
      );
    } catch (error) {
      pending = QuestLoadState(
        data: _state.pending.data,
        error: questErrorFor(error),
      );
    }
    if (_disposed || version != _pendingVersion) return;
    _state = QuestsHomeState(pending: pending, catalog: _state.catalog);
    _notify();
  }

  Future<void> loadCatalog() async {
    if (_disposed) return;
    final version = ++_catalogVersion;
    _state = QuestsHomeState(
      pending: _state.pending,
      catalog: _state.catalog.loading(),
    );
    _notify();
    QuestLoadState<List<Quest>> catalog;
    try {
      catalog = QuestLoadState(
        data: List.unmodifiable(await getCatalog.execute()),
      );
    } catch (error) {
      catalog = QuestLoadState(
        data: _state.catalog.data,
        error: questErrorFor(error),
      );
    }
    if (_disposed || version != _catalogVersion) return;
    _state = QuestsHomeState(pending: _state.pending, catalog: catalog);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
