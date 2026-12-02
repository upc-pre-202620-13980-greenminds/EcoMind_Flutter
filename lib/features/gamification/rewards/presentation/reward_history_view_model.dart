import 'package:flutter/foundation.dart';

import '../domain/reward_date_range.dart';
import '../domain/reward_history.dart';
import '../domain/reward_history_repository.dart';

class RewardHistoryViewModel extends ChangeNotifier {
  RewardHistoryViewModel({
    required this._repository,
    DateTime Function() clock = DateTime.now,
  }) : _clock = clock,
       initialRange = RewardDateRange.lastThirtyDays(clock()) {
    _range = initialRange;
  }

  final RewardHistoryRepository _repository;
  final DateTime Function() _clock;
  late DateTime _asOf;
  final RewardDateRange initialRange;
  late RewardDateRange _range;
  List<RewardHistoryEntry> _items = const [];
  RewardHistoryFailure? _failure;
  bool _isLoading = false;
  bool _hasNext = false;
  int _nextPage = 0;
  int _generation = 0;

  RewardDateRange get range => _range;
  List<RewardHistoryEntry> get items => _items;
  RewardHistoryFailure? get failure => _failure;
  bool get isLoading => _isLoading;
  bool get hasNext => _hasNext;
  bool get hasCustomRange => range != initialRange;
  bool get canRetry =>
      failure == RewardHistoryFailure.connection ||
      failure == RewardHistoryFailure.unavailable;

  Future<void> load() => _loadRange(initialRange);

  Future<void> applyRange(RewardDateRange range) async {
    if (range == _range) return;
    await _loadRange(range);
  }

  Future<void> resetRange() => applyRange(initialRange);

  Future<void> loadMore() async {
    if (!isLoading && hasNext && failure == null) await _requestPage();
  }

  Future<void> retry() async {
    if (isLoading || !canRetry) return;
    if (_nextPage == 0) _asOf = _clock().toUtc();
    await _requestPage();
  }

  Future<void> _loadRange(RewardDateRange range) {
    _generation++;
    // Keep the same upper bound for every page and retry in this range.
    _asOf = _clock().toUtc();
    _range = range;
    _items = const [];
    _hasNext = false;
    _nextPage = 0;
    return _requestPage();
  }

  Future<void> _requestPage() async {
    final generation = _generation;
    final range = _range;
    final page = _nextPage;
    final asOf = _asOf;
    _isLoading = true;
    _failure = null;
    notifyListeners();

    try {
      final result = await _repository.getPage(range, page, asOf: asOf);
      if (generation != _generation) return;
      final seenIds = {for (final item in _items) item.id};
      _items = List.unmodifiable([
        ..._items,
        ...result.items.where((item) => seenIds.add(item.id)),
      ]);
      _hasNext = result.hasNext;
      _nextPage = page + 1;
    } on RewardHistoryException catch (error) {
      if (generation != _generation) return;
      _failure = error.failure;
      if (failure == RewardHistoryFailure.sessionExpired ||
          failure == RewardHistoryFailure.forbidden) {
        _items = const [];
        _hasNext = false;
      }
    } catch (_) {
      if (generation != _generation) return;
      _failure = RewardHistoryFailure.unavailable;
    } finally {
      if (generation == _generation) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    // Pending results belong to a screen that no longer owns them.
    _generation++;
    super.dispose();
  }
}
