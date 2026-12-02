import '../domain/community_location_repository.dart';

class OpenCommunityLocationSettingsUseCase {
  const OpenCommunityLocationSettingsUseCase({required this.repository});
  final CommunityLocationRepository repository;
  Future<void> execute() => repository.openLocationSettings();
}
