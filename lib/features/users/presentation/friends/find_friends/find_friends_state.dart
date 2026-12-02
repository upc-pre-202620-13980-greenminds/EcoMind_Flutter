import 'package:ecomind_parents/features/users/domain/user_search_result.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class FindFriendsState {
  const new({
    this.query = '',
    this.results = const [],
    this.isLoading = false,
    this.errorMessage,
    this.sendingToUserId,
    this.errorUserId,
    this.rowError,
  });

  final String query;
  final List<UserSearchResult> results;
  final bool isLoading;
  // The search failed
  final UsersError? errorMessage;
  // Row whose request is being sent
  final int? sendingToUserId;
  // Row whose request failed, with the reason shown under it
  final int? errorUserId;
  final UsersError? rowError;

  // The errors and the row being sent are not kept by copyWith: a new change clears them
  FindFriendsState copyWith({
    String? query,
    List<UserSearchResult>? results,
    bool? isLoading,
    UsersError? errorMessage,
    int? sendingToUserId,
    int? errorUserId,
    UsersError? rowError,
  }) {
    return FindFriendsState(
      query: query ?? this.query,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      sendingToUserId: sendingToUserId,
      errorUserId: errorUserId,
      rowError: rowError,
    );
  }
}
