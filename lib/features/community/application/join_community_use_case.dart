import '../domain/community_repository.dart';

class JoinCommunityUseCase {
  const JoinCommunityUseCase({required this.repository});
  final CommunityRepository repository;
  Future<void> execute(int communityId) => repository.join(communityId);
}
