import 'package:get_it/get_it.dart';
import 'package:ecomind_parents/core/app_database.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import 'domain/community_repository.dart';
import 'domain/community_locality_repository.dart';
import 'domain/community_location_repository.dart';
import 'infrastructure/community_repository_impl.dart';
import 'infrastructure/local_community_locality_repository.dart';
import 'infrastructure/local/community_locality_dao.dart';
import 'infrastructure/device_community_location_repository.dart';
import 'community_view_model_factory.dart';

void registerCommunityDependencies(GetIt locator) {
  locator.registerLazySingleton<CommunityRepository>(
    () => CommunityRepositoryImpl(
      sessionRepository: locator<SessionRepository>(),
    ),
  );
  locator.registerLazySingleton<CommunityLocationRepository>(
    () => const DeviceCommunityLocationRepository(),
  );
  locator.registerLazySingleton<CommunityLocalityRepository>(
    () => LocalCommunityLocalityRepository(
      sessions: locator<SessionRepository>(),
      dao: CommunityLocalityDao(locator<AppDatabase>()),
    ),
  );
  locator.registerLazySingleton<CommunityViewModelFactory>(
    () => CommunityViewModelFactory(
      repository: locator<CommunityRepository>(),
      locationRepository: locator<CommunityLocationRepository>(),
      localityRepository: locator<CommunityLocalityRepository>(),
    ),
  );
}
