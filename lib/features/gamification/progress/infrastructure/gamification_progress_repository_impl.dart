import 'dart:io';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';

import '../domain/gamification_progress.dart';
import '../domain/gamification_progress_repository.dart';
import 'remote/gamification_progress_api.dart';

class GamificationProgressRepositoryImpl
    implements GamificationProgressRepository {
  const GamificationProgressRepositoryImpl({required this.api});

  final GamificationProgressApi api;

  @override
  Future<GamificationProgress> getMyProgress(Session session) async {
    try {
      final dto = await api.getMyProgress(session.accessToken);
      if (dto.userId != session.accountId) {
        throw const FormatException('Unexpected progress owner');
      }
      return dto.toDomain();
    } on ApiException catch (error) {
      if (error.statusCode == HttpStatus.unauthorized) {
        throw const GamificationProgressSessionExpired();
      }
      rethrow;
    }
  }
}
