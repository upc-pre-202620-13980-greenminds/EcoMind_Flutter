import '../domain/quest_exception.dart';

import 'dart:async';
import 'dart:io';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

Object questFailureCause(Object error) {
  if (error is ParallelWaitError) {
    final Iterable<AsyncError?> errors = switch (error.errors) {
      (AsyncError? a, AsyncError? b) => [a, b],
      (AsyncError? a, AsyncError? b, AsyncError? c) => [a, b, c],
      List<AsyncError?> errors => errors,
      _ => const [],
    };
    for (final failure in errors) {
      if (failure != null) return questFailureCause(failure.error);
    }
  }
  return error;
}

String questFailureText(
  Object error,
  AppLocalizations l10n, {
  bool collaborative = false,
}) {
  final cause = questFailureCause(error);
  if (cause is QuestException) {
    if (cause.error == QuestError.sessionExpired) {
      return l10n.questsSessionExpired;
    }
    if (cause.error == QuestError.connection) return l10n.errorConnection;
  }
  if (cause is ApiException && cause.statusCode == 401) {
    return l10n.questsSessionExpired;
  }
  if (cause is SocketException ||
      cause is TimeoutException ||
      cause is http.ClientException) {
    return l10n.errorConnection;
  }
  return collaborative ? l10n.partyError : l10n.errorUnknown;
}

// Only technical identifiers: no headers, tokens, response bodies or personal data.
void reportQuestFailure(String operation, Object error) {
  if (!kDebugMode) return;
  final cause = questFailureCause(error);
  final detail = cause is ApiException
      ? 'HTTP ${cause.statusCode}, code=${cause.code.replaceAll(RegExp(r'[^A-Z0-9_]'), '').substring(0, cause.code.replaceAll(RegExp(r'[^A-Z0-9_]'), '').length.clamp(0, 64))}'
      : '${cause.runtimeType}';
  debugPrint('[quests] $operation: $detail');
}
