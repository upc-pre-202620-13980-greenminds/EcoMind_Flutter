class SettingsState {
  const new({
    this.isSigningOut = false,
    this.isSignedOut = false,
    this.signOutFailed = false,
  });

  final bool isSigningOut;
  // True once the session was removed, so the screen opens Sign in
  final bool isSignedOut;
  // The session could not be removed from the device
  final bool signOutFailed;

  // The error is not kept by copyWith: a new change clears it
  SettingsState copyWith({
    bool? isSigningOut,
    bool? isSignedOut,
    bool? signOutFailed,
  }) {
    return SettingsState(
      isSigningOut: isSigningOut ?? this.isSigningOut,
      isSignedOut: isSignedOut ?? this.isSignedOut,
      signOutFailed: signOutFailed ?? false,
    );
  }
}
