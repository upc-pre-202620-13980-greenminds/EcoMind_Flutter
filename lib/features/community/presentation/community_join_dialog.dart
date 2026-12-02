import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/community.dart';
import 'community_widgets.dart';

class CommunityJoinDialog extends StatefulWidget {
  const CommunityJoinDialog({
    super.key,
    required this.community,
    this.loadCreatorName,
  });

  final Community community;
  final Future<String?> Function()? loadCreatorName;

  @override
  State<CommunityJoinDialog> createState() => _CommunityJoinDialogState();
}

class _CommunityJoinDialogState extends State<CommunityJoinDialog> {
  Community get community => widget.community;
  late Future<String?>? _creatorName = widget.loadCreatorName?.call();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final light = Theme.of(context).brightness == Brightness.light;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: light
          ? const Color(0xFFE4F5DA)
          : colors.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    Column(
                      children: [
                        SizedBox(
                          height: 58,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: 0.79,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: 12,
                                  right: 8,
                                ),
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    community.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          constraints: const BoxConstraints(minHeight: 84),
                          margin: const EdgeInsets.symmetric(horizontal: 7),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 54),
                                child: community.isTopic
                                    ? FutureBuilder<String?>(
                                        future: _creatorName,
                                        builder: (context, snapshot) => Row(
                                          children: [
                                            Expanded(
                                              child: _detail(
                                                l10n.communityJoinCreator,
                                                snapshot.connectionState ==
                                                        ConnectionState.waiting
                                                    ? '…'
                                                    : snapshot.data ??
                                                          l10n.communityCreatorUnavailable,
                                              ),
                                            ),
                                            if (snapshot.hasError)
                                              SizedBox(
                                                width: 24,
                                                height: 24,
                                                child: IconButton(
                                                  tooltip: l10n
                                                      .communityCreatorRetry,
                                                  padding: EdgeInsets.zero,
                                                  iconSize: 16,
                                                  icon: const Icon(
                                                    Icons.refresh,
                                                    color: communityPrimary,
                                                  ),
                                                  onPressed: () => setState(() {
                                                    _creatorName = widget
                                                        .loadCreatorName
                                                        ?.call();
                                                  }),
                                                ),
                                              ),
                                          ],
                                        ),
                                      )
                                    : _detail(
                                        l10n.communityJoinLocality,
                                        community.locality,
                                      ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${l10n.communityFormDescription}: ',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      community.description.trim().isEmpty
                                          ? l10n.communityNoDescription
                                          : community.description,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w400,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Positioned(top: 26, right: 14, child: _logo(context)),
                  ],
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.68,
                  child: Column(
                    children: [
                      _action(
                        l10n.communityJoin,
                        communityPrimary,
                        () => Navigator.pop(context, true),
                      ),
                      const SizedBox(height: 4),
                      _action(
                        l10n.communityFormCancel,
                        const Color(0xFFD95858),
                        () => Navigator.pop(context, false),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _logo(BuildContext context) {
    final name = community.name.trim();
    final placeholder = Center(
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          color: communityPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final url = community.iconUrl;
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: const Color(0xFFE8ECE4), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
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
              semanticLabel: community.name,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (_, error, stack) => placeholder,
            ),
    );
  }

  Widget _detail(String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '$label: ',
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ),
      ),
      Expanded(
        child: Text(
          value,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: FontWeight.w400,
            height: 1.3,
          ),
        ),
      ),
    ],
  );

  Widget _action(String label, Color color, VoidCallback onPressed) => SizedBox(
    width: double.infinity,
    height: 35,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),
      child: Text(label),
    ),
  );
}
