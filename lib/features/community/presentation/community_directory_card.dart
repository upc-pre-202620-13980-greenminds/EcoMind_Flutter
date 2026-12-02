import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/community.dart';
import 'community_widgets.dart';

class CommunityDirectoryCard extends StatelessWidget {
  const CommunityDirectoryCard({
    super.key,
    required this.community,
    required this.isMember,
    required this.onOpen,
    this.enabled = true,
  });

  final Community community;
  final bool isMember;
  final bool enabled;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topic = community.isTopic;
    final colors = Theme.of(context).colorScheme;
    final border = Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFE8ECE4)
        : colors.outlineVariant;
    final name = community.name.trim();
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    final placeholder = Center(
      child: Text(
        initial,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: communityPrimary,
        ),
      ),
    );
    final url = community.iconUrl;
    return Container(
      constraints: BoxConstraints(minHeight: topic ? 56 : 60),
      padding: EdgeInsets.symmetric(horizontal: topic ? 8 : 7, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(topic ? 22 : 32),
        border: Border.all(color: border, width: topic ? 1.7 : 3.3),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: border, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 3,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: url == null || url.trim().isEmpty
                ? placeholder
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, stack) => placeholder,
                  ),
          ),
          SizedBox(width: topic ? 8 : 10),
          Expanded(
            child: Text(
              community.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: topic ? 13 : 15,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 51,
            height: topic ? 28 : 36,
            child: FilledButton(
              onPressed: enabled ? onOpen : null,
              style: FilledButton.styleFrom(
                backgroundColor: communityPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  isMember ? l10n.communityEnter : l10n.communityJoin,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
