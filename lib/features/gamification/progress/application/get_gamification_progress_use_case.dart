import 'package:ecomind_parents/features/iam/domain/session.dart';

import '../domain/gamification_progress.dart';
import '../domain/gamification_progress_repository.dart';

class GetGamificationProgressUseCase {
  const GetGamificationProgressUseCase({required this.repository});

  final GamificationProgressRepository repository;

  Future<GamificationProgress> execute(Session session) {
    return repository.getMyProgress(session);
  }
}
