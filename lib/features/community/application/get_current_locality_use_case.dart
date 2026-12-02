import '../domain/community_location_repository.dart';

class GetCurrentLocalityUseCase {
  const GetCurrentLocalityUseCase(this.repository);

  final CommunityLocationRepository repository;

  Future<String> call() => repository.getCurrentLocality();
}
