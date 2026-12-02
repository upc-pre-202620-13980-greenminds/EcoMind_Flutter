import 'package:ecomind_parents/features/users/application/redeem_invitation_code_use_case.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/invite_friends/invite_friends_state.dart';
import 'package:flutter/material.dart';

class InviteFriendsViewModel extends ChangeNotifier {
  final RedeemInvitationCodeUseCase redeemInvitationCode;

  new({required this.redeemInvitationCode});

  InviteFriendsState _state = InviteFriendsState();
  InviteFriendsState get state => _state;

  void onCodeChange(String code) {
    _state = _state.copyWith(code: code);
    notifyListeners();
  }

  Future<void> redeemCode() async {
    if (_state.isSending) {
      return;
    }
    _state = _state.copyWith(isSending: true);
    notifyListeners();

    try {
      // The use case removes the space and checks the format before calling the backend
      final friendship = await redeemInvitationCode.execute(_state.code);
      _state = _state.copyWith(
        isSending: false,
        sentFriendshipId: friendship.id,
      );
    } on UsersException catch (e) {
      _state = _state.copyWith(isSending: false, codeError: e.error);
    } catch (e) {
      _state = _state.copyWith(isSending: false, codeError: UsersError.unknown);
    }
    notifyListeners();
  }

  // The request can end after the screen was closed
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
