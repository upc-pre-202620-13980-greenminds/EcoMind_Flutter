import 'package:ecomind_parents/core/widgets/empty_state_message.dart';
import 'package:ecomind_parents/features/iam/presentation/help/faq_answer_page.dart';
import 'package:ecomind_parents/features/iam/presentation/help/faq_entries.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_widgets.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Frequently asked questions (HU-030), grouped by category as in the student app
class FaqPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = faqEntries(l10n);

    // The categories keep the order of the first question of each one
    final categories = <String, List<FaqEntry>>{};
    for (final entry in entries) {
      categories.putIfAbsent(entry.category, () => []).add(entry);
    }

    return SettingsScaffold(
      title: l10n.faqTitle,
      children: [
        // Scenario of HU-030 when there are no questions to show
        if (entries.isEmpty)
          EmptyStateMessage(title: l10n.faqTitle, message: l10n.faqEmpty)
        else
          for (final category in categories.entries) ...[
            SettingsSectionTitle(text: category.key),
            SettingsGroup(
              children: [
                for (final entry in category.value)
                  SettingsNavigationRow(
                    title: entry.question,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FaqAnswerPage(entry: entry),
                      ),
                    ),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}
