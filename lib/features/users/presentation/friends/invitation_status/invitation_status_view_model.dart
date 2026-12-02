import 'package:ecomind_parents/features/users/application/get_invitation_status_use_case.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invitation_status/invitation_status_state.dart';
import 'package:flutter/material.dart';

class InvitationStatusViewModel extends ChangeNotifier {
  final GetInvitationStatusUseCase getInvitationStatus;

  new({required this.getInvitationStatus});

  InvitationStatusState _state = InvitationStatusState();
  InvitationStatusState get state => _state;

  // Called when the screen is shown and by "Try again"
  Future<void> loadStatus(int friendshipId) async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final invitation = await getInvitationStatus.execute(friendshipId);
      _state = InvitationStatusState(invitation: invitation);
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

  // The load can end after the screen was closed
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
