import '../domain/community_repository.dart';

class LeaveCommunityUseCase {
  const LeaveCommunityUseCase({required this.repository});
  final CommunityRepository repository;
  Future<void> execute(int communityId) => repository.leave(communityId);
}
