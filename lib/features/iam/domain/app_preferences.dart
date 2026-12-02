// Languages of the application: English (en_US) and Spanish (es_419)
enum AppLanguage { english, spanish }

// "system" follows the light or dark mode of the phone
enum AppTheme { light, dark, system }

// Preferences of the device, chosen in Settings. They do not depend on the
// account, so they also apply before signing in.
class AppPreferences {
  // Null until the user chooses one: the language of the phone is used
  final AppLanguage? language;
  final AppTheme theme;

  const new({this.language, this.theme = AppTheme.system});
}
