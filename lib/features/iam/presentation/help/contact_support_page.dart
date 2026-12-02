import 'package:ecomind_parents/features/iam/presentation/settings/settings_widgets.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactSupportPage extends StatelessWidget {
  const ContactSupportPage({super.key});

  // These destinations match the contact links in the original EcoMind web app.
  static const _email = 'soporte@ecomind.app';
  static const _phone = '+51987654321';

  Future<void> _open(BuildContext context, Uri destination) async {
    try {
      if (await launchUrl(destination, mode: LaunchMode.externalApplication)) {
        return;
      }
    } on PlatformException {
      // A device without a matching app can still copy the contact details.
    }
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.supportAppUnavailable),
        action: SnackBarAction(
          label: l10n.supportCopy,
          onPressed: () {
            Clipboard.setData(ClipboardData(text: destination.path));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsScaffold(
      title: l10n.helpContactTitle,
      children: [
        const SizedBox(height: 16),
        SettingsDescription(text: l10n.helpContactDetails),
        SettingsGroup(
          children: [
            SettingsNavigationRow(
              title: l10n.supportEmail,
              subtitle: _email,
              onTap: () => _open(context, Uri(scheme: 'mailto', path: _email)),
            ),
            SettingsNavigationRow(
              title: l10n.supportPhone,
              subtitle: '+51 987 654 321',
              onTap: () => _open(context, Uri(scheme: 'tel', path: _phone)),
            ),
          ],
        ),
      ],
    );
  }
}
