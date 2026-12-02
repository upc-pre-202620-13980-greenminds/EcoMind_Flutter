import '../domain/community_location_repository.dart';

class GetCurrentLocalityUseCase {
  const GetCurrentLocalityUseCase({required this.repository});

  final CommunityLocationRepository repository;

  Future<String> execute() => repository.getCurrentLocality();
}
