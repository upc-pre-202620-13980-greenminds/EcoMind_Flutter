import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:ecomind_parents/features/iam/domain/app_preferences_repository.dart';
import 'package:ecomind_parents/features/iam/infrastructure/app_preferences_dao.dart';

// The backend does not store the language or the theme, so they live on the device
class AppPreferencesRepositoryImpl implements AppPreferencesRepository {
  final AppPreferencesDao dao;

  const new({required this.dao});

  @override
  Future<AppPreferences> getPreferences() async {
    final row = await dao.getRow();
    if (row == null) {
      return const AppPreferences();
    }
    // The enums are stored by name; an unknown value goes back to the default
    return AppPreferences(
      language: AppLanguage.values.asNameMap()[row['language']],
      theme: AppTheme.values.asNameMap()[row['theme']] ?? AppTheme.system,
    );
  }

  @override
  Future<void> saveLanguage(AppLanguage language) {
    return dao.saveLanguage(language.name);
  }

  @override
  Future<void> saveTheme(AppTheme theme) {
    return dao.saveTheme(theme.name);
  }
}
