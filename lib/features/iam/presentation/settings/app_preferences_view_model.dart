import 'package:ecomind_parents/features/iam/application/get_app_preferences_use_case.dart';
import 'package:ecomind_parents/features/iam/application/set_language_use_case.dart';
import 'package:ecomind_parents/features/iam/application/set_theme_use_case.dart';
import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/app_preferences_state.dart';
import 'package:flutter/material.dart';

// Only one for the whole application: MaterialApp listens to it, and the
// Language and Theme screens change it
class AppPreferencesViewModel extends ChangeNotifier {
  final GetAppPreferencesUseCase getAppPreferences;
  final SetLanguageUseCase setLanguage;
  final SetThemeUseCase setTheme;

  new({
    required this.getAppPreferences,
    required this.setLanguage,
    required this.setTheme,
  });

  AppPreferencesState _state = AppPreferencesState();
  AppPreferencesState get state => _state;

  // Called once in main(), before the first screen
  Future<void> load() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final preferences = await getAppPreferences.execute();
      _state = AppPreferencesState(
        language: preferences.language,
        theme: preferences.theme,
      );
    } catch (e) {
      // Without the stored values the phone settings are used
      _state = AppPreferencesState();
    }
    notifyListeners();
  }

  // The change is shown at once; then it is stored for the next start
  Future<void> selectLanguage(AppLanguage language) async {
    _state = _state.copyWith(language: language);
    notifyListeners();

    try {
      await setLanguage.execute(language);
    } catch (e) {
      _state = _state.copyWith(saveFailed: true);
      notifyListeners();
    }
  }

  Future<void> selectTheme(AppTheme theme) async {
    _state = _state.copyWith(theme: theme);
    notifyListeners();

    try {
      await setTheme.execute(theme);
    } catch (e) {
      _state = _state.copyWith(saveFailed: true);
      notifyListeners();
    }
  }
}
