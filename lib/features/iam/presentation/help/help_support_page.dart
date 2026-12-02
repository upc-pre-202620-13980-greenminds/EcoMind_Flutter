import 'package:ecomind_parents/features/iam/presentation/help/faq_page.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_widgets.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class HelpSupportPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SettingsScaffold(
      title: l10n.helpSupportTitle,
      children: [
        SettingsSectionTitle(text: l10n.helpSupportQuestion),
        SettingsGroup(
          children: [
            SettingsNavigationRow(
              title: l10n.faqTitle,
              subtitle: l10n.faqSubtitle,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FaqPage()),
              ),
            ),
            SettingsNavigationRow(
              title: l10n.helpContactTitle,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScaffold(
                    title: l10n.helpContactTitle,
                    children: [
                      const SizedBox(height: 16),
                      SettingsDescription(text: l10n.helpContactDetails),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
