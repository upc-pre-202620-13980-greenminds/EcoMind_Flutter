import 'package:ecomind_parents/features/users/application/get_friend_requests_use_case.dart';
import 'package:ecomind_parents/features/users/application/respond_friend_request_use_case.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_requests/friend_requests_state.dart';
import 'package:flutter/material.dart';

class FriendRequestsViewModel extends ChangeNotifier {
  final GetFriendRequestsUseCase getFriendRequests;
  final RespondFriendRequestUseCase respondFriendRequest;

  new({required this.getFriendRequests, required this.respondFriendRequest});

  FriendRequestsState _state = FriendRequestsState();
  FriendRequestsState get state => _state;

  // Also used by "Try again" and after answering a request
  Future<void> loadRequests() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final requests = await getFriendRequests.execute();
      _state = FriendRequestsState(requests: requests);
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

  Future<void> accept(int friendshipId) => _answer(friendshipId, true);

  Future<void> decline(int friendshipId) => _answer(friendshipId, false);

  Future<void> _answer(int friendshipId, bool accepted) async {
    if (_state.answeringId != null) {
      return;
    }
    _state = _state.copyWith(answeringId: friendshipId);
    notifyListeners();

    try {
      await respondFriendRequest.execute(friendshipId, accepted: accepted);
      // The answered request leaves "Received", so the list is read again
      await loadRequests();
      return;
    } on UsersException catch (e) {
      _state = _state.copyWith(
        errorFriendshipId: friendshipId,
        rowError: e.error,
      );
    } catch (e) {
      _state = _state.copyWith(
        errorFriendshipId: friendshipId,
        rowError: UsersError.unknown,
      );
    }
    notifyListeners();
  }

  // A load or an answer can end after the screen was closed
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
    super.dispose();
  }
}
