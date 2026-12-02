import 'package:ecomind_parents/l10n/app_localizations.dart';

// A frequently asked question (HU-030). The texts are fixed, as in the
// student app, so they live in the ARB files and not in the backend.
class FaqEntry {
  final int id;
  final String category;
  final String question;
  final String answer;

  const new({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });
}

// Same questions and categories as the Kotlin application
List<FaqEntry> faqEntries(AppLocalizations l10n) {
  return [
    FaqEntry(
      id: 1,
      category: l10n.faqCategoryGettingStarted,
      question: l10n.faqWhatIsEcoMindQuestion,
      answer: l10n.faqWhatIsEcoMindAnswer,
    ),
    FaqEntry(
      id: 2,
      category: l10n.faqCategoryGettingStarted,
      question: l10n.faqCompleteQuestQuestion,
      answer: l10n.faqCompleteQuestAnswer,
    ),
    FaqEntry(
      id: 3,
      category: l10n.faqCategoryEcopointsRanking,
      question: l10n.faqEarnEcopointsQuestion,
      answer: l10n.faqEarnEcopointsAnswer,
    ),
    FaqEntry(
      id: 4,
      category: l10n.faqCategoryEcopointsRanking,
      question: l10n.faqRankingQuestion,
      answer: l10n.faqRankingAnswer,
    ),
    FaqEntry(
      id: 5,
      category: l10n.faqCategoryGemsStore,
      question: l10n.faqGetGemsQuestion,
      answer: l10n.faqGetGemsAnswer,
    ),
    FaqEntry(
      id: 6,
      category: l10n.faqCategoryFamilyCommunity,
      question: l10n.faqCommunityEventQuestion,
      answer: l10n.faqCommunityEventAnswer,
    ),
  ];
}
