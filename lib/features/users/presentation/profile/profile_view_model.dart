import 'package:ecomind_parents/features/iam/application/sign_out_use_case.dart';
import 'package:ecomind_parents/features/monetization/application/get_equipped_cosmetics_use_case.dart';
import 'package:ecomind_parents/features/monetization/domain/equipped_cosmetics.dart';
import 'package:ecomind_parents/features/users/application/get_commitment_use_case.dart';
import 'package:ecomind_parents/features/users/application/get_current_profile_use_case.dart';
import 'package:ecomind_parents/features/users/application/get_my_achievements_use_case.dart';
import 'package:ecomind_parents/features/users/domain/user_profile.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_state.dart';
import 'package:flutter/material.dart';

// Shared by the Profile tab and the top bar, which shows the balances of the same profile
class ProfileViewModel extends ChangeNotifier {
  final GetCurrentProfileUseCase getCurrentProfile;
  final SignOutUseCase signOutUseCase;
  final GetCommitmentUseCase getCommitment;
  final GetMyAchievementsUseCase getMyAchievements;
  final GetEquippedCosmeticsUseCase getEquippedCosmetics;

  new({
    required this.getCurrentProfile,
    required this.signOutUseCase,
    required this.getCommitment,
    required this.getMyAchievements,
    required this.getEquippedCosmetics,
  });

  ProfileState _state = ProfileState();
  ProfileState get state => _state;
  int _profileRequest = 0;
  bool _signingOut = false;

  Future<void> loadProfile() async {
    if (_signingOut) return;
    final request = ++_profileRequest;
    _state = _state.copyWith(isLoading: true, isSessionExpired: false);
    notifyListeners();

    try {
      final profile = await getCurrentProfile.execute();
      // The commitment is on the device, so it is read with the profile
      final commitment = await getCommitment.execute();
      if (request != _profileRequest) return;
      _state = _state.copyWith(
        profile: profile,
        isLoading: false,
        commitment: commitment,
      );
    } on UsersException catch (e) {
      if (request != _profileRequest) return;
      if (e.error == UsersError.sessionExpired) {
        await signOutUseCase.execute();
        if (request != _profileRequest) return;
        _state = ProfileState(isSessionExpired: true);
      } else {
        _state = _state.copyWith(isLoading: false, errorMessage: e.error);
      }
    } catch (e) {
      if (request != _profileRequest) return;
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: UsersError.unknown,
      );
    }
    notifyListeners();

    if (_state.profile != null) {
      await Future.wait<void>([
        _loadEquippedCosmetics(request),
        _loadAchievements(request),
      ]);
    }
  }

  Future<void> _loadEquippedCosmetics(int request) async {
    EquippedCosmetics equipped;
    try {
      equipped = await getEquippedCosmetics.execute();
    } catch (_) {
      equipped = const EquippedCosmetics();
    }
    if (request != _profileRequest) return;
    _state = _state.copyWith(equippedCosmetics: equipped);
    notifyListeners();
  }

  // A failure only hides the list of medals, the rest of the profile stays
  Future<void> _loadAchievements(int request) async {
    _state = _state.copyWith(
      isLoadingAchievements: true,
      achievementsFailed: false,
    );
    notifyListeners();

    try {
      final achievements = await getMyAchievements.execute();
      if (request != _profileRequest) return;
      _state = _state.copyWith(
        isLoadingAchievements: false,
        achievements: achievements,
      );
    } catch (e) {
      if (request != _profileRequest) return;
      _state = _state.copyWith(
        isLoadingAchievements: false,
        achievementsFailed: true,
      );
    }
    notifyListeners();
  }

  void selectTab(ProfileTab tab) {
    _state = _state.copyWith(selectedTab: tab);
    notifyListeners();
  }

  // Called by Edit profile, so the new name is shown without asking the backend again
  void onProfileUpdated(UserProfile profile) {
    _state = _state.copyWith(profile: profile);
    notifyListeners();
  }

  // Called by the commitment screen, so the card shows the new text right away
  void onCommitmentSaved(String commitment) {
    _state = _state.copyWith(commitment: commitment);
    notifyListeners();
  }

  Future<void> signOut() async {
    if (_signingOut) return;
    _signingOut = true;
    // Ignore any refresh still running for this account.
    _profileRequest++;
    _state = ProfileState();
    notifyListeners();
    try {
      await signOutUseCase.execute();
    } finally {
      _signingOut = false;
    }
  }
}
