import 'package:ecomind_parents/core/widgets/screen_header.dart';
import 'package:flutter/material.dart';

// Frame of the Settings screens: "‹" header and the content, without the top bar,
// so the gear cannot open Settings again
class SettingsScaffold extends StatelessWidget {
  const new({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: title),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsSectionTitle extends StatelessWidget {
  const new({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 11),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class SettingsDescription extends StatelessWidget {
  const new({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

// Light card with a thin border that groups the rows, with a line between them
class SettingsGroup extends StatelessWidget {
  const new({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
            children[i],
          ],
        ],
      ),
    );
  }
}

// Row that opens another screen: title, current value and an arrow (frame 69)
class SettingsNavigationRow extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    required this.onTap,
    this.value,
    this.subtitle,
  });
  final String title;
  final VoidCallback onTap;
  final String? value;
  // Gray line under the title, such as in Help & support
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentValue = value;
    final description = subtitle;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (description != null)
                        Text(
                          description,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (currentValue != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: Text(
                      currentValue,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                // The arrow is decorative, so the screen reader skips it
                ExcludeSemantics(
                  child: Icon(Icons.chevron_right, color: colorScheme.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Options of frames 73 and 74: the whole row selects it. The rows must be
// inside a RadioGroup, which keeps the selected value.
class SettingsOptionRow<T> extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    required this.value,
    required this.isSelected,
  });
  final String label;
  final T value;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      value: value,
      controlAffinity: ListTileControlAffinity.trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

// The screen reader announces the message as soon as it appears
class SettingsErrorText extends StatelessWidget {
  const new({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ),
    );
  }
}
