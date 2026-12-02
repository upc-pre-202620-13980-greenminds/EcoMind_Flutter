import '../domain/community_repository.dart';
import '../domain/post_reactions.dart';

class SetPostReactionUseCase {
  const SetPostReactionUseCase({required this.repository});
  final CommunityRepository repository;
  Future<void> execute(int postId, PostReactionType type) =>
      repository.setPostReaction(postId, type);
}
