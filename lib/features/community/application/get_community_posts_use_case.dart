import '../domain/community_repository.dart';
import '../domain/community_post.dart';

class GetCommunityPostsUseCase {
  const GetCommunityPostsUseCase({required this.repository});
  final CommunityRepository repository;
  Future<List<CommunityPost>> execute(int communityId) =>
      repository.getPosts(communityId);
}
