import 'package:ecomind_parents/features/iam/presentation/settings/settings_state.dart';
import 'package:flutter/material.dart';

class SettingsViewModel extends ChangeNotifier {
  // The same sign out of the profile, so the data of the account is also cleared
  final Future<void> Function() signOut;

  new({required this.signOut});

  SettingsState _state = SettingsState();
  SettingsState get state => _state;

  Future<void> logOut() async {
    if (_state.isSigningOut) {
      return;
    }
    _state = _state.copyWith(isSigningOut: true);
    notifyListeners();

    try {
      await signOut();
      _state = _state.copyWith(isSigningOut: false, isSignedOut: true);
    } catch (e) {
      _state = _state.copyWith(isSigningOut: false, signOutFailed: true);
    }
    notifyListeners();
  }

  // Signing out can end after the screen was closed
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
