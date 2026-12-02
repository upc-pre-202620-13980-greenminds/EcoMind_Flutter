import 'package:ecomind_parents/features/users/application/get_friend_profile_use_case.dart';
import 'package:ecomind_parents/features/users/application/remove_friend_use_case.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friend_profile/friend_profile_state.dart';
import 'package:flutter/material.dart';

class FriendProfileViewModel extends ChangeNotifier {
  final GetFriendProfileUseCase getFriendProfile;
  final RemoveFriendUseCase removeFriend;

  new({required this.getFriendProfile, required this.removeFriend});

  FriendProfileState _state = FriendProfileState();
  FriendProfileState get state => _state;

  // Called when the screen is shown and by "Try again"
  Future<void> loadProfile(int friendId) async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final profile = await getFriendProfile.execute(friendId);
      _state = FriendProfileState(profile: profile);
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

  void requestRemoval() {
    _state = _state.copyWith(isConfirmingRemoval: true);
    notifyListeners();
  }

  void cancelRemoval() {
    _state = _state.copyWith(isConfirmingRemoval: false);
    notifyListeners();
  }

  Future<void> confirmRemoval() async {
    final friendshipId = _state.profile?.friendshipId;
    if (friendshipId == null || _state.isRemoving) {
      return;
    }
    _state = _state.copyWith(isRemoving: true);
    notifyListeners();

    try {
      await removeFriend.execute(friendshipId);
      _state = _state.copyWith(isRemoving: false, isRemoved: true);
    } on UsersException catch (e) {
      // The card stays open with the reason of the backend, so the user can try again
      _state = _state.copyWith(isRemoving: false, removeError: e.error);
    } catch (e) {
      _state = _state.copyWith(
        isRemoving: false,
        removeError: UsersError.unknown,
      );
    }
    notifyListeners();
  }

  // A load or the removal can end after the screen was closed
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
