enum LocalityFailure {
  permissionDenied,
  permissionDeniedForever,
  precisionInsufficient,
  locationDisabled,
  locationUnavailable,
  geocodingUnavailable,
}

class LocalityException implements Exception {
  const LocalityException(this.reason);

  final LocalityFailure reason;
}

abstract class CommunityLocationRepository {
  Future<String> getCurrentLocality();
  Future<void> openAppSettings();
  Future<void> openLocationSettings();
}
