import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/iam/presentation/help/help_support_page.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/app_preferences_view_model.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/language_page.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/preference_names.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_view_model.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_widgets.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/theme_page.dart';
import 'package:ecomind_parents/features/iam/presentation/sign_in/sign_in_page.dart';
import 'package:ecomind_parents/features/iam/presentation/sign_in/sign_in_view_model.dart';
import 'package:ecomind_parents/features/iam/presentation/terms/terms_page.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Frame 69 of the student app. "Account information" (frames 71 and 72) is
// left out, as in the Kotlin application.
class SettingsPage extends StatefulWidget {
  final SettingsViewModel viewModel;
  final AppPreferencesViewModel preferences;
  // The notification preferences belong to Users, so the caller opens them
  final Future<void> Function(BuildContext context)
  onOpenNotificationPreferences;

  const new({
    super.key,
    required this.viewModel,
    required this.preferences,
    required this.onOpenNotificationPreferences,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(onStateChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(onStateChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  // After signing out only Sign in is left, so back cannot return to the account
  void onStateChanged() {
    if (widget.viewModel.state.isSignedOut && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => SignInPage(viewModel: getIt<SignInViewModel>()),
        ),
        (route) => false,
      );
    }
  }

  void openPage(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([widget.viewModel, widget.preferences]),
      builder: (context, child) {
        final state = widget.viewModel.state;
        final preferences = widget.preferences.state;

        return SettingsScaffold(
          title: l10n.topBarSettings,
          children: [
            SettingsSectionTitle(text: l10n.settingsPreferences),
            SettingsGroup(
              children: [
                SettingsNavigationRow(
                  title: l10n.settingsNotificationPreferences,
                  onTap: () => widget.onOpenNotificationPreferences(context),
                ),
                SettingsNavigationRow(
                  title: l10n.settingsLanguage,
                  value: shownLanguage(
                    preferences.language,
                    context,
                  ).text(l10n),
                  onTap: () =>
                      openPage(LanguagePage(viewModel: widget.preferences)),
                ),
                SettingsNavigationRow(
                  title: l10n.settingsTheme,
                  value: preferences.theme.text(l10n),
                  onTap: () =>
                      openPage(ThemePage(viewModel: widget.preferences)),
                ),
              ],
            ),
            SettingsSectionTitle(text: l10n.settingsHelp),
            SettingsGroup(
              children: [
                SettingsNavigationRow(
                  title: l10n.termsTitle,
                  onTap: () => openPage(const TermsPage()),
                ),
                SettingsNavigationRow(
                  title: l10n.settingsHelpSupport,
                  onTap: () => openPage(const HelpSupportPage()),
                ),
              ],
            ),
            const SizedBox(height: 26),
            _SignOutRow(
              isLoading: state.isSigningOut,
              onPressed: widget.viewModel.logOut,
            ),
            if (state.signOutFailed)
              SettingsErrorText(text: l10n.settingsSignOutFailed),
          ],
        );
      },
    );
  }
}

// Light red row of the design; it cannot be pressed again while the session is closing
class _SignOutRow extends StatelessWidget {
  const new({required this.isLoading, required this.onPressed});
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return Semantics(
      button: true,
      enabled: !isLoading,
      child: Material(
        color: colorScheme.errorContainer,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: isLoading ? null : onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Center(
              child: Text(
                isLoading ? l10n.settingsSigningOut : l10n.signOut,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: colorScheme.error,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
