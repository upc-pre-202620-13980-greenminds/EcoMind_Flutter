import '../domain/quest_exception.dart';

class QuestLoadState<T> {
  const QuestLoadState({this.data, this.error, this.isLoading = false});
  final T? data;
  final QuestError? error;
  final bool isLoading;
  bool get hasData => data != null;
  bool get hasError => error != null;
  T get requireData => data as T;
  QuestLoadState<T> loading() => QuestLoadState(data: data, isLoading: true);
}

QuestError questErrorFor(Object error) =>
    error is QuestException ? error.error : QuestError.unknown;
