import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class AchievementMessage extends StatelessWidget {
  const new({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null)
              Center(
                child: TextLink(
                  text: AppLocalizations.of(context).commitmentRetry,
                  onPressed: onRetry,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String achievementErrorMessage(AppLocalizations l10n, UsersError error) {
  return switch (error) {
    UsersError.sessionExpired => l10n.achievementSessionExpired,
    UsersError.connection => l10n.errorConnection,
    _ => l10n.achievementLoadFailed,
  };
}
