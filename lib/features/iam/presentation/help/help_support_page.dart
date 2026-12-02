import 'package:ecomind_parents/features/iam/presentation/help/faq_page.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_widgets.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Help & support of the student app: for now it only leads to the frequently
// asked questions; the Kotlin application has no contact data either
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
          ],
        ),
      ],
    );
  }
}
