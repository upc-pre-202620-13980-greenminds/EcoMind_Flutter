import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:flutter/material.dart';

class AppPreferencesState {
  const new({
    this.language,
    this.theme = AppTheme.system,
    this.isLoading = false,
    this.languageSaveFailed = false,
    this.themeSaveFailed = false,
  });

  // Null follows the language of the phone
  final AppLanguage? language;
  final AppTheme theme;
  final bool isLoading;
  // The choice is applied, but it could not be stored on the device
  final bool languageSaveFailed;
  final bool themeSaveFailed;

  // English uses en_US and Spanish es_419, as the ARB files of the application
  Locale? get locale => switch (language) {
    AppLanguage.english => const Locale('en', 'US'),
    AppLanguage.spanish => const Locale('es', '419'),
    null => null,
  };

  ThemeMode get themeMode => switch (theme) {
    AppTheme.light => ThemeMode.light,
    AppTheme.dark => ThemeMode.dark,
    AppTheme.system => ThemeMode.system,
  };

  AppPreferencesState copyWith({
    AppLanguage? language,
    AppTheme? theme,
    bool? isLoading,
    bool? languageSaveFailed,
    bool? themeSaveFailed,
  }) {
    return AppPreferencesState(
      language: language ?? this.language,
      theme: theme ?? this.theme,
      isLoading: isLoading ?? this.isLoading,
      languageSaveFailed: languageSaveFailed ?? this.languageSaveFailed,
      themeSaveFailed: themeSaveFailed ?? this.themeSaveFailed,
    );
  }
}
