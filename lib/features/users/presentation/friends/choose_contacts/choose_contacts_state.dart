import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/user_search_result.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class ChooseContactsState {
  const new({
    this.query = '',
    this.contacts = const [],
    this.selected = const [],
    this.isLoading = false,
    this.errorMessage,
    this.isSending = false,
    this.sendError,
    this.sent,
  });

  final String query;
  // Users that can be invited and are not selected
  final List<UserSearchResult> contacts;
  final List<UserSearchResult> selected;
  final bool isLoading;
  // The search failed
  final UsersError? errorMessage;
  final bool isSending;
  // First reason of the backend when some invitations were not sent
  final UsersError? sendError;
  // Requests created when every invitation was sent; the screen then closes
  final List<Friendship>? sent;

  // The errors are not kept by copyWith: a new change clears them
  ChooseContactsState copyWith({
    String? query,
    List<UserSearchResult>? contacts,
    List<UserSearchResult>? selected,
    bool? isLoading,
    UsersError? errorMessage,
    bool? isSending,
    UsersError? sendError,
    List<Friendship>? sent,
  }) {
    return ChooseContactsState(
      query: query ?? this.query,
      contacts: contacts ?? this.contacts,
      selected: selected ?? this.selected,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSending: isSending ?? this.isSending,
      sendError: sendError,
      sent: sent ?? this.sent,
    );
  }
}
