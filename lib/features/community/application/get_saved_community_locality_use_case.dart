import '../domain/community_locality_repository.dart';

class GetSavedCommunityLocalityUseCase {
  const GetSavedCommunityLocalityUseCase({required this.repository});
  final CommunityLocalityRepository repository;
  Future<String?> execute() => repository.getLocality();
}
