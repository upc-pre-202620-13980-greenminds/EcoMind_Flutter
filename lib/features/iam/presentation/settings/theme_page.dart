import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/app_preferences_view_model.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/preference_names.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_widgets.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Frame 74, with the "System" option that follows the phone
class ThemePage extends StatelessWidget {
  // Shared with MaterialApp, so this screen does not dispose it
  final AppPreferencesViewModel viewModel;
  const new({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final state = viewModel.state;

        return SettingsScaffold(
          title: l10n.settingsTheme,
          children: [
            SettingsDescription(text: l10n.settingsThemeDescription),
            RadioGroup<AppTheme>(
              groupValue: state.theme,
              onChanged: (theme) {
                if (theme != null) {
                  viewModel.selectTheme(theme);
                }
              },
              child: SettingsGroup(
                children: [
                  for (final theme in AppTheme.values)
                    SettingsOptionRow<AppTheme>(
                      label: theme.text(l10n),
                      value: theme,
                      isSelected: theme == state.theme,
                    ),
                ],
              ),
            ),
            if (state.themeSaveFailed) ...[
              SettingsErrorText(text: l10n.settingsSaveFailed),
              TextButton(
                onPressed: () => viewModel.selectTheme(state.theme),
                child: Text(l10n.profileTryAgain),
              ),
            ],
          ],
        );
      },
    );
  }
}
