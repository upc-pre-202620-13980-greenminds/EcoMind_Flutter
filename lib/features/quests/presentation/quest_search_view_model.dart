import 'quest_feature_view_model.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../application/search_quests_use_case.dart';
import '../domain/quest.dart';
import '../domain/quest_filters.dart';
import 'quest_load_state.dart';

class QuestSearchState {
  const QuestSearchState({
    this.query = '',
    this.filters = const QuestFilters(),
    this.results = const QuestLoadState(),
  });
  final String query;
  final QuestFilters filters;
  final QuestLoadState<List<Quest>> results;
}

class QuestSearchViewModel extends ChangeNotifier {
  QuestSearchViewModel({required this.searchQuests, this.feature});
  final QuestFeatureViewModel? feature;
  final SearchQuestsUseCase searchQuests;
  QuestSearchState _state = const QuestSearchState();
  QuestSearchState get state => _state;
  Timer? _debounce;
  bool _disposed = false;
  int _version = 0;

  void changeQuery(String query, {bool search = true}) {
    if (_disposed) return;
    cancelDebounce();
    ++_version; // Ignore responses for the previous query even during the debounce.
    _state = QuestSearchState(
      query: query,
      filters: _state.filters,
      results: _state.results,
    );
    if (search) _debounce = Timer(const Duration(milliseconds: 350), load);
  }

  void cancelDebounce() => _debounce?.cancel();
  Future<void> applyFilters(QuestFilters filters) {
    _state = QuestSearchState(
      query: _state.query,
      filters: filters,
      results: _state.results,
    );
    return load();
  }

  Future<void> load() async {
    if (_disposed) return;
    cancelDebounce();
    final version = ++_version;
    final query = _state.query.trim();
    final filters = _state.filters;
    _state = QuestSearchState(
      query: _state.query,
      filters: filters,
      results: _state.results.loading(),
    );
    if (!_disposed) notifyListeners();
    QuestLoadState<List<Quest>> next;
    try {
      next = QuestLoadState(
        data: List.unmodifiable(
          await searchQuests.execute(query, filters: filters),
        ),
      );
    } catch (error) {
      next = QuestLoadState(error: questErrorFor(error));
    }
    if (_disposed || version != _version) return;
    _state = QuestSearchState(
      query: _state.query,
      filters: filters,
      results: next,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
