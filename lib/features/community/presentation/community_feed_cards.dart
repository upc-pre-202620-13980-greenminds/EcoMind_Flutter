import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/community_achievement.dart';
import '../domain/community_post.dart';
import 'community_widgets.dart';

class CommunityAwardCard extends StatelessWidget {
  const CommunityAwardCard({super.key, required this.achievement});

  final CommunityAchievement achievement;

  @override
  Widget build(BuildContext context) => CommunityCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3D6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Color(0xFFDAA437),
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (achievement.description?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(achievement.description!),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class CommunityNewsCard extends StatelessWidget {
  const CommunityNewsCard({super.key, required this.post});

  final CommunityPost post;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = post.createdAt?.toLocal();
    return CommunityCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE5FFD8),
                  child: Icon(Icons.eco_outlined, color: communityPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    post.authorId == null
                        ? l10n.communitySystemAuthor
                        : l10n.communityMemberAuthor,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(post.content),
            if (post.imageUrl?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  post.imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, error, stack) => const SizedBox.shrink(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.favorite_border,
                  size: 18,
                  color: communityPrimary,
                ),
                const SizedBox(width: 6),
                Text(l10n.communityReactions(post.likes)),
                if (date != null) ...[
                  const Spacer(),
                  Flexible(
                    child: Text(
                      DateFormat.yMd(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(date),
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
