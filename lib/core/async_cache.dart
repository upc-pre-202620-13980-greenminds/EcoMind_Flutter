/// Short-lived, account-keyed snapshots and coalesced reads. Never caches failures.
class AsyncCache {
  final _values = <Object, ({Object? value, DateTime expires})>{};
  final _pending = <Object, Future<Object?>>{};
  int _generation = 0;

  T? peek<T>(Object key, {bool allowExpired = false}) {
    final cached = _values[key];
    if (cached == null ||
        (!allowExpired && !DateTime.now().isBefore(cached.expires))) {
      return null;
    }
    return cached.value as T?;
  }

  Future<T> read<T>(
    Object key,
    Future<T> Function() fetch, {
    Duration lifetime = Duration.zero,
  }) {
    final cached = _values[key];
    if (lifetime > Duration.zero &&
        cached != null &&
        DateTime.now().isBefore(cached.expires)) {
      return Future.value(cached.value as T);
    }
    final pending = _pending[key];
    if (pending != null) return pending.then((value) => value as T);
    final generation = _generation;
    late final Future<T> request;
    request = Future<T>.sync(fetch)
        .then((value) {
          if (generation == _generation && lifetime > Duration.zero) {
            put(key, value, lifetime: lifetime);
          }
          return value;
        })
        .whenComplete(() {
          if (identical(_pending[key], request)) _pending.remove(key);
        });
    _pending[key] = request;
    return request;
  }

  void put(Object key, Object? value, {required Duration lifetime}) {
    _values[key] = (value: value, expires: DateTime.now().add(lifetime));
  }

  void clear() {
    _generation++;
    _values.clear();
    _pending.clear();
  }
}
