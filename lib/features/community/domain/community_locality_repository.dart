abstract interface class CommunityLocalityRepository {
  Future<String?> getLocality();
  Future<void> saveLocality(String locality);
}
