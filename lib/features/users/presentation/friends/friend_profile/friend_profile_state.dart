import 'package:ecomind_parents/features/users/domain/friend_profile.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class FriendProfileState {
  const new({
    this.profile,
    this.isLoading = false,
    this.errorMessage,
    this.isConfirmingRemoval = false,
    this.isRemoving = false,
    this.removeError,
    this.isRemoved = false,
  });

  // Null until the first load ends
  final FriendProfile? profile;
  final bool isLoading;
  // The profile could not be loaded
  final UsersError? errorMessage;
  // The confirmation card is open (frame 14)
  final bool isConfirmingRemoval;
  final bool isRemoving;
  final UsersError? removeError;
  // True once the backend removed the friendship, so the screen closes
  final bool isRemoved;

  // The errors are not kept by copyWith: a new change clears them
  FriendProfileState copyWith({
    FriendProfile? profile,
    bool? isLoading,
    UsersError? errorMessage,
    bool? isConfirmingRemoval,
    bool? isRemoving,
    UsersError? removeError,
    bool? isRemoved,
  }) {
    return FriendProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isConfirmingRemoval: isConfirmingRemoval ?? this.isConfirmingRemoval,
      isRemoving: isRemoving ?? this.isRemoving,
      removeError: removeError,
      isRemoved: isRemoved ?? this.isRemoved,
    );
  }
}
