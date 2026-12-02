import 'package:ecomind_parents/features/iam/domain/session.dart';

import 'gamification_progress.dart';

abstract interface class GamificationProgressRepository {
  Future<GamificationProgress> getMyProgress(Session session);
}

class GamificationProgressSessionExpired implements Exception {
  const GamificationProgressSessionExpired();
}
