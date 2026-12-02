import '../domain/community_location_repository.dart';

class OpenCommunityAppSettingsUseCase {
  const OpenCommunityAppSettingsUseCase({required this.repository});
  final CommunityLocationRepository repository;
  Future<void> execute() => repository.openAppSettings();
}
