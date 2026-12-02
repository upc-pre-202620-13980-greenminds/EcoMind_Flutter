import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/features/iam/presentation/help/faq_entries.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_widgets.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

// Answer of one question: category, question, answer and a link back to the list
class FaqAnswerPage extends StatelessWidget {
  final FaqEntry entry;
  const new({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return SettingsScaffold(
      title: l10n.faqTitle,
      children: [
        const SizedBox(height: 6),
        Text(
          entry.category,
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            entry.question,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              fontSize: 20,
              height: 1.3,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          entry.answer,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            height: 1.5,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextLink(
            text: l10n.faqBackToQuestions,
            fontSize: 14,
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ],
    );
  }
}
