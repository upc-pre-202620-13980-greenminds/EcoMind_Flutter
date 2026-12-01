import 'dart:async';

import 'package:ecomind_parents/core/async_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('identical in-flight reads share one request and fresh snapshots are reused', () async {
    final cache = AsyncCache();
    final result = Completer<int>();
    var requests = 0;
    Future<int> fetch() {
      requests++;
      return result.future;
    }

    final first = cache.read(
      (1, 'plan'),
      fetch,
      lifetime: const Duration(seconds: 15),
    );
    final second = cache.read(
      (1, 'plan'),
      fetch,
      lifetime: const Duration(seconds: 15),
    );
    expect(requests, 1);
    result.complete(7);
    expect(await first, 7);
    expect(await second, 7);
    expect(
      await cache.read(
        (1, 'plan'),
        fetch,
        lifetime: const Duration(seconds: 15),
      ),
      7,
    );
    expect(requests, 1);
  });

  test('an invalidated pending response cannot overwrite newer data', () async {
    final cache = AsyncCache();
    final old = Completer<int>();
    final first = cache.read(
      'plan',
      () => old.future,
      lifetime: const Duration(seconds: 15),
    );
    cache.clear();
    expect(
      await cache.read(
        'plan',
        () async => 2,
        lifetime: const Duration(seconds: 15),
      ),
      2,
    );
    old.complete(1);
    expect(await first, 1);
    expect(
      await cache.read(
        'plan',
        () async => 3,
        lifetime: const Duration(seconds: 15),
      ),
      2,
    );
  });

  test('failed reads can be retried and account keys stay separate', () async {
    final cache = AsyncCache();
    await expectLater(
      cache.read((1, 'plan'), () async => throw StateError('Network')),
      throwsStateError,
    );
    expect(
      await cache.read(
        (1, 'plan'),
        () async => 1,
        lifetime: const Duration(seconds: 15),
      ),
      1,
    );
    expect(
      await cache.read(
        (2, 'plan'),
        () async => 2,
        lifetime: const Duration(seconds: 15),
      ),
      2,
    );
    expect(
      await cache.read(
        (1, 'plan'),
        () async => 3,
        lifetime: const Duration(seconds: 15),
      ),
      1,
    );
  });
}
