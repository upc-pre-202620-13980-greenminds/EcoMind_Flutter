import 'dart:async';
import 'dart:io';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/quests/domain/quest_exception.dart';
import 'package:http/http.dart' as http;

Future<T> guardQuestsRequest<T>(
  SessionRepository sessions,
  Future<T> Function(Session) request,
) async {
  final session = await sessions.getSession();
  if (session == null || session.isExpired(DateTime.now())) {
    throw const QuestException(QuestError.sessionExpired);
  }
  try {
    return await request(session);
  } on ApiException catch (error) {
    throw QuestException(switch (error.statusCode) {
      401 => QuestError.sessionExpired,
      403 => QuestError.forbidden,
      404 => QuestError.notFound,
      409 => QuestError.conflict,
      422 => QuestError.invalidState,
      400 || 410 => QuestError.invalidState,
      >= 500 => QuestError.connection,
      _ => QuestError.unknown,
    });
  } on TimeoutException {
    throw const QuestException(QuestError.connection);
  } on SocketException {
    throw const QuestException(QuestError.connection);
  } on http.ClientException {
    throw const QuestException(QuestError.connection);
  }
}
