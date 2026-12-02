import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/app_preferences_view_model.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/preference_names.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_widgets.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Frame 73: the new language is applied as soon as it is selected
class LanguagePage extends StatelessWidget {
  // Shared with MaterialApp, so this screen does not dispose it
  final AppPreferencesViewModel viewModel;
  const new({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final l10n = AppLocalizations.of(context);
        final state = viewModel.state;
        final selected = shownLanguage(state.language, context);

        return SettingsScaffold(
          title: l10n.settingsLanguage,
          children: [
            SettingsDescription(text: l10n.settingsLanguageDescription),
            RadioGroup<AppLanguage>(
              groupValue: selected,
              onChanged: (language) {
                if (language != null) {
                  viewModel.selectLanguage(language);
                }
              },
              child: SettingsGroup(
                children: [
                  for (final language in AppLanguage.values)
                    SettingsOptionRow<AppLanguage>(
                      label: language.text(l10n),
                      value: language,
                      isSelected: language == selected,
                    ),
                ],
              ),
            ),
            if (state.languageSaveFailed) ...[
              SettingsErrorText(text: l10n.settingsSaveFailed),
              TextButton(
                onPressed: () => viewModel.selectLanguage(selected),
                child: Text(l10n.profileTryAgain),
              ),
            ],
          ],
        );
      },
    );
  }
}
