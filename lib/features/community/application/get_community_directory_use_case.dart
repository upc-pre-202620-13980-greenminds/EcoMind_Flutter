import '../domain/community_repository.dart';
import '../domain/community.dart';

class GetCommunityDirectoryUseCase {
  const GetCommunityDirectoryUseCase({required this.repository});
  final CommunityRepository repository;
  Future<CommunityDirectory> execute(String locality) =>
      repository.getDirectory(locality);
}
