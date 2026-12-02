import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

extension AppLanguageName on AppLanguage {
  // Each language is written in itself, as in the student app
  String text(AppLocalizations l10n) => switch (this) {
    AppLanguage.english => l10n.settingsLanguageEnglish,
    AppLanguage.spanish => l10n.settingsLanguageSpanish,
  };
}

extension AppThemeName on AppTheme {
  String text(AppLocalizations l10n) => switch (this) {
    AppTheme.light => l10n.settingsThemeLight,
    AppTheme.dark => l10n.settingsThemeDark,
    AppTheme.system => l10n.settingsThemeSystem,
  };
}

// Without a choice the application uses the language of the phone, so that
// one is shown as selected
AppLanguage shownLanguage(AppLanguage? chosen, BuildContext context) {
  if (chosen != null) {
    return chosen;
  }
  return Localizations.localeOf(context).languageCode == 'es'
      ? AppLanguage.spanish
      : AppLanguage.english;
}
