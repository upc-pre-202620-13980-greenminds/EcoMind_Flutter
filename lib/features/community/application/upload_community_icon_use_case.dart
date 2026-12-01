import '../domain/community_directory_repository.dart';
import '../domain/community_icon.dart';

class UploadCommunityIconUseCase {
  const UploadCommunityIconUseCase({required this.repository});

  final CommunityDirectoryRepository repository;

  Future<String> execute(CommunityIcon icon) =>
      repository.uploadCommunityIcon(icon);
}
