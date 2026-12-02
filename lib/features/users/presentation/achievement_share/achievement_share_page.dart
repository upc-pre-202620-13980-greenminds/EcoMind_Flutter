import 'package:ecomind_parents/core/widgets/screen_header.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_message.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'achievement_share_view_model.dart';

class AchievementSharePage extends StatefulWidget {
  const AchievementSharePage({
    super.key,
    required this.name,
    required this.viewModel,
    required this.onSignIn,
  });

  final String name;
  final AchievementShareViewModel viewModel;
  final VoidCallback onSignIn;

  @override
  State<AchievementSharePage> createState() => _AchievementSharePageState();
}

class _AchievementSharePageState extends State<AchievementSharePage> {
  AchievementShareViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.load();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmAchievementShare),
        content: Text(l10n.confirmAchievementShareBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.shareAchievement),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await viewModel.submit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: l10n.shareAchievement),
            Expanded(
              child: ListenableBuilder(
                listenable: viewModel,
                builder: (context, _) {
                  final share = viewModel.share;
                  final error = viewModel.error;
                  final expired = error == UsersError.sessionExpired;
                  final published = share?.isPublished == true;
                  final pendingDestinationMissing =
                      viewModel.destinationLocked &&
                      !viewModel.communities.any(
                        (item) => item.id == viewModel.communityId,
                      );
                  final canSubmit =
                      share == null && viewModel.communityId != null;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      Text(
                        widget.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      if (viewModel.busy)
                        LinearProgressIndicator(semanticsLabel: l10n.loading),
                      if (error != null) ...[
                        Text(
                          achievementErrorMessage(l10n, error),
                          style: TextStyle(color: colors.error),
                        ),
                        TextButton(
                          onPressed: expired ? widget.onSignIn : viewModel.load,
                          child: Text(
                            expired ? l10n.signInButton : l10n.profileTryAgain,
                          ),
                        ),
                      ],
                      if (share != null) ...[
                        ListTile(
                          leading: Icon(
                            published
                                ? Icons.check_circle_outline
                                : Icons.schedule,
                          ),
                          title: Text(
                            published
                                ? l10n.achievementSharePublished
                                : l10n.achievementSharePending,
                          ),
                          subtitle: published
                              ? null
                              : Text(l10n.achievementSharePendingBody),
                        ),
                        if (!published)
                          OutlinedButton(
                            onPressed: viewModel.busy ? null : viewModel.load,
                            child: Text(l10n.refreshAchievementShare),
                          ),
                      ] else if (!expired) ...[
                        if (pendingDestinationMissing)
                          Text(l10n.previousAchievementDestination),
                        if (viewModel.communities.isEmpty &&
                            error == null &&
                            !viewModel.busy)
                          Text(l10n.achievementShareNoCommunities)
                        else if (viewModel.communities.isNotEmpty) ...[
                          Text(l10n.achievementShareSelectCommunity),
                          const SizedBox(height: 8),
                          for (final community in viewModel.communities)
                            ListTile(
                              leading: Icon(
                                viewModel.communityId == community.id
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                              ),
                              title: Text(community.name),
                              selected: viewModel.communityId == community.id,
                              enabled:
                                  !viewModel.busy &&
                                  !viewModel.destinationLocked,
                              onTap: () => viewModel.select(community.id),
                            ),
                        ],
                        if (canSubmit)
                          FilledButton(
                            onPressed: viewModel.busy ? null : _confirm,
                            child: Text(l10n.shareAchievement),
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
