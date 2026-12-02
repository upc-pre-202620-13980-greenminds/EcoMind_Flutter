import '../domain/community_event_repository.dart';
import '../domain/community_icon.dart';

class UploadEventImageUseCase {
  const UploadEventImageUseCase({required this.repository});
  final CommunityEventRepository repository;
  Future<String> execute(CommunityIcon image) =>
      repository.uploadEventImage(image);
}
