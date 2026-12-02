import 'package:ecomind_parents/features/iam/application/get_app_preferences_use_case.dart';
import 'package:ecomind_parents/features/iam/application/set_language_use_case.dart';
import 'package:ecomind_parents/features/iam/application/set_theme_use_case.dart';
import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:ecomind_parents/features/iam/domain/app_preferences_repository.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/app_preferences_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AppPreferencesViewModel buildViewModel(_AppPreferencesRepositoryFake fake) {
    return AppPreferencesViewModel(
      getAppPreferences: GetAppPreferencesUseCase(repository: fake),
      setLanguage: SetLanguageUseCase(repository: fake),
      setTheme: SetThemeUseCase(repository: fake),
    );
  }

  group('AppPreferencesViewModel', () {
    test('follows the phone when nothing was chosen', () async {
      final viewModel = buildViewModel(_AppPreferencesRepositoryFake());

      await viewModel.load();

      expect(viewModel.state.locale, isNull);
      expect(viewModel.state.themeMode, ThemeMode.system);
    });

    test('applies the stored language and theme', () async {
      final fake = _AppPreferencesRepositoryFake()
        ..stored = const AppPreferences(
          language: AppLanguage.spanish,
          theme: AppTheme.dark,
        );
      final viewModel = buildViewModel(fake);

      await viewModel.load();

      expect(viewModel.state.locale, const Locale('es', '419'));
      expect(viewModel.state.themeMode, ThemeMode.dark);
    });

    test('stores a new language and uses en_US for English', () async {
      final fake = _AppPreferencesRepositoryFake();
      final viewModel = buildViewModel(fake);

      await viewModel.selectLanguage(AppLanguage.english);

      expect(fake.stored.language, AppLanguage.english);
      expect(viewModel.state.locale, const Locale('en', 'US'));
      expect(viewModel.state.saveFailed, isFalse);
    });

    test('keeps the theme on screen when it cannot be stored', () async {
      final fake = _AppPreferencesRepositoryFake()..failSave = true;
      final viewModel = buildViewModel(fake);

      await viewModel.selectTheme(AppTheme.light);

      expect(viewModel.state.themeMode, ThemeMode.light);
      expect(viewModel.state.saveFailed, isTrue);
    });
  });
}

class _AppPreferencesRepositoryFake implements AppPreferencesRepository {
  AppPreferences stored = const AppPreferences();
  bool failSave = false;

  @override
  Future<AppPreferences> getPreferences() async => stored;

  @override
  Future<void> saveLanguage(AppLanguage language) async {
    if (failSave) {
      throw Exception('database');
    }
    stored = AppPreferences(language: language, theme: stored.theme);
  }

  @override
  Future<void> saveTheme(AppTheme theme) async {
    if (failSave) {
      throw Exception('database');
    }
    stored = AppPreferences(language: stored.language, theme: theme);
  }
}
