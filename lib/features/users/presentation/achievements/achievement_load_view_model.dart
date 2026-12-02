import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:flutter/foundation.dart';

class AchievementLoadState<T> {
  final T? data;
  final UsersError? error;

  const AchievementLoadState.loading() : data = null, error = null;
  const AchievementLoadState.loaded(T this.data) : error = null;
  const AchievementLoadState.failed(UsersError this.error) : data = null;
}

abstract class AchievementLoadViewModel<T> extends ChangeNotifier {
  AchievementLoadState<T> _state = AchievementLoadState<T>.loading();
  AchievementLoadState<T> get state => _state;

  bool _loading = false;
  bool _disposed = false;

  Future<void> load() async {
    if (_loading || _disposed) return;
    _loading = true;
    _state = AchievementLoadState<T>.loading();
    notifyListeners();

    try {
      _state = AchievementLoadState<T>.loaded(await fetch());
    } on UsersException catch (error) {
      _state = AchievementLoadState<T>.failed(error.error);
    } catch (_) {
      _state = AchievementLoadState<T>.failed(UsersError.unknown);
    } finally {
      _loading = false;
    }
    if (!_disposed) notifyListeners();
  }

  @protected
  Future<T> fetch();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
