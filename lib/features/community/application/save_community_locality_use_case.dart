import '../domain/community_locality_repository.dart';

class SaveCommunityLocalityUseCase {
  const SaveCommunityLocalityUseCase({required this.repository});
  final CommunityLocalityRepository repository;
  Future<void> execute(String locality) => repository.saveLocality(locality);
}
