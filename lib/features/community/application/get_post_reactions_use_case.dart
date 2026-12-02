import '../domain/community_repository.dart';
import '../domain/post_reactions.dart';

class GetPostReactionsUseCase {
  const GetPostReactionsUseCase({required this.repository});
  final CommunityRepository repository;
  Future<PostReactions> execute(int postId) =>
      repository.getPostReactions(postId);
}
