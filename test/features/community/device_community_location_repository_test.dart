import 'dart:async';

import 'package:ecomind_parents/features/community/domain/community_location_repository.dart';
import 'package:ecomind_parents/features/community/infrastructure/device_community_location_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GeolocatorPlatform previous;
  late _LocationPlatform platform;
  setUp(() {
    previous = GeolocatorPlatform.instance;
    platform = _LocationPlatform();
    GeolocatorPlatform.instance = platform;
  });
  tearDown(() => GeolocatorPlatform.instance = previous);

  test(
    'upgrades an existing approximate permission before requesting location',
    () async {
      platform
        ..accuracy = LocationAccuracyStatus.reduced
        ..timeoutFirst = false;
      await expectLater(
        const DeviceCommunityLocationRepository().getCurrentLocality(),
        throwsA(
          isA<LocalityException>().having(
            (error) => error.reason,
            'reason',
            LocalityFailure.geocodingUnavailable,
          ),
        ),
      );
      expect(platform.permissionRequests, 1);
      expect(platform.accuracy, LocationAccuracyStatus.precise);
      expect(platform.settings.length, 1);
    },
  );

  test(
    'explains approximate permission after both providers time out',
    () async {
      platform
        ..accuracy = LocationAccuracyStatus.reduced
        ..upgradePermission = false
        ..alwaysTimeout = true;
      await expectLater(
        const DeviceCommunityLocationRepository().getCurrentLocality(),
        throwsA(
          isA<LocalityException>().having(
            (error) => error.reason,
            'reason',
            LocalityFailure.precisionInsufficient,
          ),
        ),
      );
      expect(platform.permissionRequests, 1);
      expect(platform.settings.length, 2);
    },
  );

  test(
    'requests a GPS capable fix rather than low accuracy network only',
    () async {
      platform.timeoutFirst = false;
      await expectLater(
        const DeviceCommunityLocationRepository().getCurrentLocality(),
        throwsA(isA<LocalityException>()),
      );
      expect(platform.settings.single.accuracy, LocationAccuracy.high);
    },
  );

  test(
    'retries with Android LocationManager when cached position is stale',
    () async {
      platform.cached = _position(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      await expectLater(
        const DeviceCommunityLocationRepository().getCurrentLocality(),
        throwsA(isA<LocalityException>()),
      );
      expect(platform.settings.length, 2);
      final fallback = platform.settings.last as AndroidSettings;
      expect(fallback.forceLocationManager, isTrue);
      expect(fallback.accuracy, LocationAccuracy.high);
    },
  );

  test(
    'uses a recent cached fix after timeout without a second location request',
    () async {
      platform.cached = _position(
        DateTime.now().subtract(const Duration(seconds: 10)),
      );
      await expectLater(
        const DeviceCommunityLocationRepository().getCurrentLocality(),
        throwsA(isA<LocalityException>()),
      );
      expect(platform.lastKnownCalls, 1);
      expect(platform.settings.length, 1);
    },
  );
}

Position _position(DateTime timestamp) => Position(
  longitude: -77,
  latitude: -12,
  timestamp: timestamp,
  accuracy: 50,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

class _LocationPlatform extends GeolocatorPlatform {
  bool timeoutFirst = true;
  bool alwaysTimeout = false;
  bool upgradePermission = true;
  int permissionRequests = 0;
  LocationAccuracyStatus accuracy = LocationAccuracyStatus.precise;
  Position? cached;
  int lastKnownCalls = 0;
  final settings = <LocationSettings>[];

  @override
  Future<bool> isLocationServiceEnabled() async => true;
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<LocationAccuracyStatus> getLocationAccuracy() async => accuracy;
  @override
  Future<LocationPermission> requestPermission() async {
    permissionRequests++;
    if (upgradePermission) accuracy = LocationAccuracyStatus.precise;
    return LocationPermission.whileInUse;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    settings.add(locationSettings!);
    if (alwaysTimeout || (timeoutFirst && settings.length == 1)) {
      throw TimeoutException('No network fix');
    }
    return _position(DateTime.now());
  }

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async {
    lastKnownCalls++;
    return cached;
  }
}
