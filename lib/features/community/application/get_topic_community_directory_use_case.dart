import '../domain/community_repository.dart';
import '../domain/community.dart';

class GetTopicCommunityDirectoryUseCase {
  const GetTopicCommunityDirectoryUseCase({required this.repository});
  final CommunityRepository repository;
  Future<CommunityDirectory> execute() => repository.getTopicDirectory();
}
