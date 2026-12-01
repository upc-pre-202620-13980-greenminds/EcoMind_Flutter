import '../domain/community_directory_repository.dart';

class CanCreateTopicCommunityUseCase {
  const CanCreateTopicCommunityUseCase({required this.repository});

  final CommunityDirectoryRepository repository;

  Future<bool> execute() => repository.canCreateTopicCommunity();
}
