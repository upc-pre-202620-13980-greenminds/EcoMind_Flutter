import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/community_location_repository.dart';

class DeviceCommunityLocationRepository implements CommunityLocationRepository {
  const DeviceCommunityLocationRepository();

  @override
  Future<String> getCurrentLocality() async {
    Position position;
    var reducedAccuracy = false;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocalityException(LocalityFailure.locationDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      } else if (defaultTargetPlatform == TargetPlatform.android &&
          (permission == LocationPermission.whileInUse ||
              permission == LocationPermission.always) &&
          await Geolocator.getLocationAccuracy() ==
              LocationAccuracyStatus.reduced) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocalityException(LocalityFailure.permissionDeniedForever);
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        throw const LocalityException(LocalityFailure.permissionDenied);
      }
      reducedAccuracy =
          await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 30),
          ),
        );
      } on TimeoutException {
        final recent = await Geolocator.getLastKnownPosition();
        final age = recent == null
            ? null
            : DateTime.now().difference(recent.timestamp);
        if (recent != null &&
            age != null &&
            !age.isNegative &&
            age <= const Duration(minutes: 2) &&
            recent.accuracy <= 5000) {
          position = recent;
        } else {
          position = await Geolocator.getCurrentPosition(
            locationSettings: defaultTargetPlatform == TargetPlatform.android
                ? AndroidSettings(
                    forceLocationManager: true,
                    accuracy: LocationAccuracy.high,
                    timeLimit: const Duration(seconds: 15),
                  )
                : const LocationSettings(
                    accuracy: LocationAccuracy.high,
                    timeLimit: Duration(seconds: 15),
                  ),
          );
        }
      }
    } on LocalityException {
      rethrow;
    } on PermissionDeniedException {
      throw const LocalityException(LocalityFailure.permissionDenied);
    } on LocationServiceDisabledException {
      throw const LocalityException(LocalityFailure.locationDisabled);
    } on TimeoutException {
      throw LocalityException(
        reducedAccuracy
            ? LocalityFailure.precisionInsufficient
            : LocalityFailure.locationUnavailable,
      );
    } catch (_) {
      throw const LocalityException(LocalityFailure.locationUnavailable);
    }

    try {
      final places = await Geocoding(locale: const Locale('es', 'PE'))
          .placemarkFromCoordinates(position.latitude, position.longitude)
          .timeout(const Duration(seconds: 15));
      final locality = places.firstOrNull?.locality?.trim();
      if (locality == null || locality.isEmpty) {
        throw const LocalityException(LocalityFailure.geocodingUnavailable);
      }
      return locality;
    } catch (_) {
      throw const LocalityException(LocalityFailure.geocodingUnavailable);
    }
  }

  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}
