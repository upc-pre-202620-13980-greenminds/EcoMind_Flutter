import 'package:ecomind_parents/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';

// Row of a friend or a family member: avatar, name, subtitle and an optional action.
// With onTap the whole row opens another screen and ends with an arrow.
class PersonRow extends StatelessWidget {
  const new({
    super.key,
    required this.name,
    required this.subtitle,
    this.avatarImageReference,
    this.trailing,
    this.onTap,
  });
  final String name;
  final String subtitle;
  final String? avatarImageReference;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final trailingWidget =
        trailing ??
        (onTap == null
            ? null
            // The arrow is decorative, so the screen reader skips it
            : ExcludeSemantics(
                child: Icon(Icons.chevron_right, color: colorScheme.primary),
              ));

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Row(
        spacing: 12,
        children: [
          UserAvatar(name: name, imageReference: avatarImageReference),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // "?" adds the widget only when it is not null
          ?trailingWidget,
        ],
      ),
    );

    return Column(
      children: [
        if (onTap == null)
          row
        else
          Semantics(
            button: true,
            child: InkWell(onTap: onTap, child: row),
          ),
        Divider(height: 1, thickness: 1, color: colorScheme.outlineVariant),
      ],
    );
  }
}
