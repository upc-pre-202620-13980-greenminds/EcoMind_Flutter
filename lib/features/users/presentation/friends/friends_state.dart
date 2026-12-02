import 'package:ecomind_parents/features/users/domain/friend.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';

class FriendsState {
  const new({this.overview, this.isLoading = false, this.errorMessage});

  // Null until the first load ends
  final FriendsOverview? overview;
  final bool isLoading;
  final UsersError? errorMessage;

  // The error is not kept by copyWith: a new change clears it
  FriendsState copyWith({
    FriendsOverview? overview,
    bool? isLoading,
    UsersError? errorMessage,
  }) {
    return FriendsState(
      overview: overview ?? this.overview,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}
