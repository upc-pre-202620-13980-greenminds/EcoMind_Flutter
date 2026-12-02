import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';

abstract class AppPreferencesRepository {
  Future<AppPreferences> getPreferences();
  Future<void> saveLanguage(AppLanguage language);
  Future<void> saveTheme(AppTheme theme);
}
