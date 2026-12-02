import 'dart:async';

import 'package:ecomind_parents/features/users/application/search_users_use_case.dart';
import 'package:ecomind_parents/features/users/application/send_friend_request_use_case.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/user_search_result.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/find_friends/find_friends_state.dart';
import 'package:flutter/material.dart';

class FindFriendsViewModel extends ChangeNotifier {
  // Time without typing before searching, so there is no request per letter
  static const Duration _searchDelay = Duration(milliseconds: 300);

  final SearchUsersUseCase searchUsers;
  final SendFriendRequestUseCase sendFriendRequest;

  new({required this.searchUsers, required this.sendFriendRequest});

  FindFriendsState _state = FindFriendsState();
  FindFriendsState get state => _state;

  Timer? _searchTimer;

  void onQueryChange(String query) {
    _state = _state.copyWith(query: query);
    notifyListeners();

    // Each new letter cancels the search that was waiting
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, search);
  }

  // Also used by "Try again" and when coming back from the friend requests
  Future<void> search() async {
    _searchTimer?.cancel();
    final query = _state.query;
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final results = await searchUsers.execute(query);
      // A newer search may have started while this one was running
      if (query != _state.query) {
        return;
      }
      _state = _state.copyWith(results: results, isLoading: false);
    } on UsersException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.error);
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: UsersError.unknown,
      );
    }
    notifyListeners();
  }

  Future<void> sendRequest(int userId) async {
    if (_state.sendingToUserId != null) {
      return;
    }
    _state = _state.copyWith(sendingToUserId: userId);
    notifyListeners();

    try {
      await sendFriendRequest.execute(userId);
      // The row changes to "Sent" without searching again
      _state = _state.copyWith(results: _withRequestSent(userId));
    } on UsersException catch (e) {
      _state = _state.copyWith(errorUserId: userId, rowError: e.error);
    } catch (e) {
      _state = _state.copyWith(
        errorUserId: userId,
        rowError: UsersError.unknown,
      );
    }
    notifyListeners();
  }

  List<UserSearchResult> _withRequestSent(int userId) {
    return _state.results.map((result) {
      if (result.userId != userId) {
        return result;
      }
      return UserSearchResult(
        userId: result.userId,
        name: result.name,
        socialRole: result.socialRole,
        relation: FriendRelation.requestSent,
      );
    }).toList();
  }

  // A search or a request can end after the screen was closed
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
