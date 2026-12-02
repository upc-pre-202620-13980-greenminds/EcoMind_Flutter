import 'dart:async';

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
    test('reports an unsaved theme when language succeeds', () async {
      final blocked = Completer<void>();
      final repo = _AppPreferencesRepositoryFake()
        ..beforeSaveTheme = (_) => blocked.future;
      final vm = buildViewModel(repo);
      final theme = vm.selectTheme(AppTheme.dark);
      final language = vm.selectLanguage(AppLanguage.spanish);
      await Future<void>.delayed(Duration.zero);
      blocked.completeError(Exception('storage unavailable'));
      await Future.wait([theme, language]);
      expect(repo.stored.language, AppLanguage.spanish);
      expect(repo.stored.theme, AppTheme.system);
      expect(vm.state.theme, AppTheme.dark);
      expect(
        vm.state.themeSaveFailed,
        isTrue,
        reason: 'The theme was never saved',
      );
      expect(vm.state.languageSaveFailed, isFalse);
      repo.beforeSaveTheme = null;
      await vm.selectTheme(AppTheme.dark);
      expect(vm.state.themeSaveFailed, isFalse);
      expect(repo.stored.theme, AppTheme.dark);
    });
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
      expect(viewModel.state.languageSaveFailed, isFalse);
    });

    test('keeps the theme on screen when it cannot be stored', () async {
      final fake = _AppPreferencesRepositoryFake()..failSave = true;
      final viewModel = buildViewModel(fake);

      await viewModel.selectTheme(AppTheme.light);

      expect(viewModel.state.themeMode, ThemeMode.light);
      expect(viewModel.state.themeSaveFailed, isTrue);
    });

    test(
      'saves rapid selections in order and ignores stale failures',
      () async {
        final olderWrite = Completer<void>();
        final writes = <AppTheme>[];
        final fake = _AppPreferencesRepositoryFake()
          ..beforeSaveTheme = (theme) async {
            writes.add(theme);
            if (theme == AppTheme.dark) await olderWrite.future;
          };
        final viewModel = buildViewModel(fake);
        final older = viewModel.selectTheme(AppTheme.dark);
        final newer = viewModel.selectTheme(AppTheme.light);

        await Future<void>.delayed(Duration.zero);
        expect(writes, [AppTheme.dark]);
        expect(viewModel.state.themeMode, ThemeMode.light);
        olderWrite.completeError(Exception('earlier write failed'));
        await older;
        expect(viewModel.state.themeSaveFailed, isFalse);
        await newer;
        expect(writes, [AppTheme.dark, AppTheme.light]);
        expect(fake.stored.theme, AppTheme.light);
      },
    );
  });
}

class _AppPreferencesRepositoryFake implements AppPreferencesRepository {
  AppPreferences stored = const AppPreferences();
  bool failSave = false;
  Future<void> Function(AppTheme)? beforeSaveTheme;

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
    await beforeSaveTheme?.call(theme);
    if (failSave) {
      throw Exception('database');
    }
    stored = AppPreferences(language: stored.language, theme: theme);
  }
}
