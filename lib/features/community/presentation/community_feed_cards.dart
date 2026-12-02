import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/community_achievement.dart';
import '../domain/community_post.dart';
import 'community_widgets.dart';

class _FeedCard extends StatelessWidget {
  const _FeedCard({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: Theme.of(context).brightness == Brightness.light
            ? const Color(0xFFE8ECE4)
            : Theme.of(context).colorScheme.outlineVariant,
        width: 2,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class CommunityAwardCard extends StatelessWidget {
  const CommunityAwardCard({super.key, required this.achievement});

  final CommunityAchievement achievement;

  @override
  Widget build(BuildContext context) => _FeedCard(
    radius: 26,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3D6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(
              'assets/images/img_trophy.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (achievement.description?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(
                    achievement.description!,
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                  ),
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
  const CommunityNewsCard({
    super.key,
    required this.post,
    required this.onChooseReaction,
    required this.onShowReactions,
    this.reactionCount,
  });

  final CommunityPost post;
  final VoidCallback onChooseReaction;
  final VoidCallback onShowReactions;
  final int? reactionCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = post.createdAt?.toLocal();
    final author = post.authorId == null
        ? l10n.communitySystemAuthor
        : post.authorName ?? l10n.communityMemberAuthor;
    final initial = author.characters.first.toUpperCase();
    final secondary = Theme.of(context).brightness == Brightness.light
        ? const Color(0xFF75816B)
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return _FeedCard(
      radius: 36,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFFE9F0E4),
                  foregroundColor: communityPrimary,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    author,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              post.content,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 15),
            ),
            if (post.imageUrl?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 14),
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
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 10,
                children: [
                  if (date != null)
                    Text(
                      DateFormat.yMd(locale).add_jm().format(date),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: secondary,
                      ),
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.communityChooseReaction,
                        onPressed: onChooseReaction,
                        icon: const Icon(Icons.add_reaction_outlined, size: 23),
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      Flexible(
                        child: TextButton(
                          onPressed: onShowReactions,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            foregroundColor: secondary,
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                            ),
                          ),
                          child: Text(
                            l10n.communityReactions(
                              reactionCount ?? post.likes,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
