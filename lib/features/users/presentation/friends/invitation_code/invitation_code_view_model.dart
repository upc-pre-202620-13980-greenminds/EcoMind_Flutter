import 'package:ecomind_parents/features/users/application/get_my_invitation_code_use_case.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invitation_code/invitation_code_state.dart';
import 'package:flutter/material.dart';

class InvitationCodeViewModel extends ChangeNotifier {
  final GetMyInvitationCodeUseCase getMyInvitationCode;

  new({required this.getMyInvitationCode});

  InvitationCodeState _state = InvitationCodeState();
  InvitationCodeState get state => _state;

  // Called when the screen is shown and by "Try again"
  Future<void> loadCode() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final code = await getMyInvitationCode.execute();
      // A profile without a code cannot be shared, so it is shown as an error
      _state = code == null
          ? _state.copyWith(isLoading: false, errorMessage: UsersError.unknown)
          : InvitationCodeState(code: code);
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

  void onCopied() {
    _state = _state.copyWith(isCopied: true);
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
