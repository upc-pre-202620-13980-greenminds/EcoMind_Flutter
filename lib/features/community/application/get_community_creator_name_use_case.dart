import '../domain/community_repository.dart';

class GetCommunityCreatorNameUseCase {
  const GetCommunityCreatorNameUseCase({required this.repository});
  final CommunityRepository repository;
  Future<String?> execute(int accountId) =>
      repository.getCommunityCreatorName(accountId);
}
