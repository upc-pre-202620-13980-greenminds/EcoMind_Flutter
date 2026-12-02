import '../domain/community_repository.dart';

class RemovePostReactionUseCase {
  const RemovePostReactionUseCase({required this.repository});
  final CommunityRepository repository;
  Future<void> execute(int postId) => repository.removePostReaction(postId);
}
