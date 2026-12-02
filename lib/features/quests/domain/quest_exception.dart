enum QuestError {
  sessionExpired,
  forbidden,
  notFound,
  conflict,
  invalidState,
  connection,
  unknown,
}

class QuestException implements Exception {
  const QuestException(this.error);
  final QuestError error;
  @override
  String toString() => 'QuestException($error)';
}
