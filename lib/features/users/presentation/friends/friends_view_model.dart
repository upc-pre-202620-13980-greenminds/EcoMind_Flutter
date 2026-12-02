import 'package:ecomind_parents/features/users/application/get_friends_use_case.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friends_state.dart';
import 'package:flutter/material.dart';

class FriendsViewModel extends ChangeNotifier {
  final GetFriendsUseCase getFriends;

  new({required this.getFriends});

  FriendsState _state = FriendsState();
  FriendsState get state => _state;

  // Also used by "Try again" and after a change in the friends of the user;
  // the current list stays on screen while the new one loads
  Future<void> loadFriends() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final overview = await getFriends.execute();
      _state = FriendsState(overview: overview);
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

  // The load can end after the tab was left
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
