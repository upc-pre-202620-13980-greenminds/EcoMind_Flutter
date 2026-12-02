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
  Future<void> _pendingSave = Future<void>.value();
  int _languageRevision = 0;
  int _themeRevision = 0;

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
  Future<void> selectLanguage(AppLanguage language) {
    final revision = ++_languageRevision;
    _state = _state.copyWith(language: language, languageSaveFailed: false);
    return _save(() => setLanguage.execute(language), () {
      if (revision == _languageRevision) {
        _state = _state.copyWith(languageSaveFailed: true);
        notifyListeners();
      }
    });
  }

  Future<void> selectTheme(AppTheme theme) {
    final revision = ++_themeRevision;
    _state = _state.copyWith(theme: theme, themeSaveFailed: false);
    return _save(() => setTheme.execute(theme), () {
      if (revision == _themeRevision) {
        _state = _state.copyWith(themeSaveFailed: true);
        notifyListeners();
      }
    });
  }

  Future<void> _save(Future<void> Function() write, VoidCallback onFailure) {
    final saving = _saveAfter(_pendingSave, write, onFailure);
    _pendingSave = saving;
    notifyListeners();
    return saving;
  }

  Future<void> _saveAfter(
    Future<void> previous,
    Future<void> Function() write,
    VoidCallback onFailure,
  ) async {
    // A slow write from an earlier selection must finish before the next one.
    await previous;
    try {
      await write();
    } catch (_) {
      onFailure();
    }
  }
}
