import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';

import '../domain/community_locality_repository.dart';
import 'local/community_locality_dao.dart';

class LocalCommunityLocalityRepository implements CommunityLocalityRepository {
  const LocalCommunityLocalityRepository({
    required this.sessions,
    required this.dao,
  });

  final SessionRepository sessions;
  final CommunityLocalityDao dao;

  @override
  Future<String?> getLocality() async {
    final session = await sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) return null;
    final locality = await dao.getLocality(session.accountId);
    final current = await sessions.getSession();
    if (current == null ||
        current.accountId != session.accountId ||
        current.isExpired(DateTime.now())) {
      return null;
    }
    final value = locality?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  @override
  Future<void> saveLocality(String locality) async {
    final value = locality.trim();
    if (value.isEmpty) {
      throw const FormatException('La localidad no puede estar vacía.');
    }
    final session = await sessions.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw const ApiException(
        statusCode: 401,
        code: 'UNAUTHORIZED',
        message: '',
      );
    }
    await dao.saveLocality(session.accountId, value);
  }
}
