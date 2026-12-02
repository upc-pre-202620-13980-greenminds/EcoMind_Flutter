import 'dart:async';
import 'dart:io';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:http/http.dart' as http;

import '../domain/reward_date_range.dart';
import '../domain/reward_history.dart';
import '../domain/reward_history_repository.dart';
import 'remote/reward_history_api.dart';

class RewardHistoryRepositoryImpl implements RewardHistoryRepository {
  const RewardHistoryRepositoryImpl({
    required this._api,
    required this._sessionRepository,
  });

  final RewardHistoryApi _api;
  final SessionRepository _sessionRepository;

  @override
  Future<RewardHistoryPageData> getPage(
    RewardDateRange range,
    int page, {
    DateTime? asOf,
  }) async {
    final session = await _sessionRepository.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw const RewardHistoryException(RewardHistoryFailure.sessionExpired);
    }

    final cutoff = asOf?.toUtc();
    final from = range.fromUtc;
    final rangeEnd = range.toUtc;
    final to = cutoff != null && cutoff.isBefore(rangeEnd) ? cutoff : rangeEnd;
    if (!from.isBefore(to)) {
      return RewardHistoryPageData(
        items: const [],
        page: page,
        size: 20,
        hasNext: false,
      );
    }

    try {
      final result = await _api.getPage(
        session.accessToken,
        from: from,
        to: to,
        page: page,
      );
      return result.toDomain();
    } on ApiException catch (error) {
      throw RewardHistoryException(switch (error.statusCode) {
        HttpStatus.unauthorized => RewardHistoryFailure.sessionExpired,
        HttpStatus.forbidden => RewardHistoryFailure.forbidden,
        HttpStatus.badRequest ||
        HttpStatus.unprocessableEntity => RewardHistoryFailure.invalidRange,
        _ => RewardHistoryFailure.unavailable,
      });
    } on TimeoutException {
      throw const RewardHistoryException(RewardHistoryFailure.connection);
    } on SocketException {
      throw const RewardHistoryException(RewardHistoryFailure.connection);
    } on http.ClientException {
      throw const RewardHistoryException(RewardHistoryFailure.connection);
    } on FormatException {
      throw const RewardHistoryException(RewardHistoryFailure.unavailable);
    }
  }
}
