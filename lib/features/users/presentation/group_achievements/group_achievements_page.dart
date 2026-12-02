import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/group_achievements/group_achievement.dart';
import '../../domain/users_exception.dart';
import 'group_achievements_state.dart';
import 'group_achievements_strings.dart';
import 'group_achievements_view_model.dart';

// Content for MainPage, which provides the top and bottom navigation bars.
class GroupAchievementsPage extends StatefulWidget {
  const GroupAchievementsPage({
    super.key,
    required this.viewModel,
    required this.onSignIn,
  });

  final GroupAchievementsViewModel viewModel;
  final VoidCallback onSignIn;

  @override
  State<GroupAchievementsPage> createState() => _GroupAchievementsPageState();
}

class _GroupAchievementsPageState extends State<GroupAchievementsPage> {
  GroupAchievementsViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel.loadGroups();
  }

  @override
  void didUpdateWidget(covariant GroupAchievementsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != _viewModel) _viewModel.loadGroups();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strings = GroupAchievementsStrings(
      Localizations.localeOf(context).languageCode == 'es',
    );
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final state = _viewModel.state;
        final group = state.selectedGroup;
        final isFamily = group?.key.type == AchievementGroupType.family;
        final achievements = isFamily
            ? state.achievements
            : state.achievements.where((item) => item.isEarned).toList();
        final alternatives = state.groups
            .where((item) => item.key != group?.key)
            .toList();

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        strings.title,
                        textAlign: TextAlign.center,
                        style: _heading(colors.onPrimaryContainer, 20),
                      ),
                    ),
                    if (group != null) ...[
                      const SizedBox(height: 12),
                      _GroupCard(group: group),
                      const SizedBox(height: 12),
                      Semantics(
                        header: true,
                        child: Text(
                          isFamily
                              ? strings.familyTitle
                              : strings.communityTitle,
                          style: _heading(colors.onPrimaryContainer, 16),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (achievements.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: achievements.length,
                  itemBuilder: (context, index) => _AchievementRow(
                    achievement: achievements[index],
                    strings: strings,
                  ),
                ),
              )
            else
              SliverToBoxAdapter(
                child: _status(state, strings, l10n, isFamily),
              ),
            if (group != null && alternatives.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.onPrimaryContainer,
                      side: BorderSide(color: colors.outline),
                    ),
                    onPressed: () => _chooseGroup(alternatives, strings),
                    child: Text(
                      isFamily
                          ? strings.viewCommunity
                          : alternatives.length == 1 &&
                                alternatives.single.key.type ==
                                    AchievementGroupType.family
                          ? strings.viewFamily
                          : strings.changeGroup,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _status(
    GroupAchievementsState state,
    GroupAchievementsStrings strings,
    AppLocalizations l10n,
    bool isFamily,
  ) {
    if (state.isLoading) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(semanticsLabel: l10n.loading),
        ),
      );
    }

    final (message, label, action) = switch (state.error) {
      UsersError.sessionExpired => (
        strings.signInRequired,
        l10n.signInButton,
        widget.onSignIn,
      ),
      UsersError.forbidden => (
        strings.forbidden,
        strings.refreshGroups,
        _viewModel.loadGroups,
      ),
      UsersError.connection => (
        l10n.errorConnection,
        l10n.profileTryAgain,
        _viewModel.retry,
      ),
      final UsersError _ => (
        l10n.tabError,
        l10n.profileTryAgain,
        _viewModel.retry,
      ),
      null => (
        state.selectedGroup == null
            ? strings.noGroups
            : isFamily
            ? strings.noFamilyAchievements
            : strings.noCommunityAchievements,
        null,
        null,
      ),
    };

    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        spacing: 8,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: colors.onSurface,
              ),
            ),
          ),
          if (label != null)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: colors.onPrimaryContainer,
              ),
              onPressed: action,
              child: Text(label),
            ),
        ],
      ),
    );
  }

  Future<void> _chooseGroup(
    List<AchievementGroup> alternatives,
    GroupAchievementsStrings strings,
  ) async {
    final viewModel = _viewModel;
    if (alternatives.length == 1) {
      await viewModel.selectGroup(alternatives.single.key);
      return;
    }

    final key = await showModalBottomSheet<AchievementGroupKey>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Semantics(
                header: true,
                child: Text(
                  strings.chooseGroup,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            for (final group in alternatives)
              ListTile(
                title: Text(group.name),
                subtitle: Text(_groupTypeLabel(context, group.key.type)),
                onTap: () => Navigator.pop(context, group.key),
              ),
          ],
        ),
      ),
    );
    if (key != null && mounted && identical(viewModel, _viewModel)) {
      await viewModel.selectGroup(key);
    }
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final AchievementGroup group;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(group.name, style: _heading(colors.onSurface, 16)),
            Text(
              _groupTypeLabel(context, group.key.type),
              style: _detail(colors.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.achievement, required this.strings});

  final GroupAchievement achievement;
  final GroupAchievementsStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final awardedAt = achievement.awardedAt;
    final detail = awardedAt == null
        ? achievement.description?.trim()
        : strings.awarded(
            DateFormat.yMMMd(l10n.localeName).format(awardedAt.toLocal()),
          );

    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 75),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 12),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        achievement.name ?? strings.unknownAchievement,
                        style: _heading(colors.onSurface, 14),
                      ),
                      if (detail != null && detail.isNotEmpty)
                        Text(detail, style: _detail(colors.onSurface)),
                    ],
                  ),
                ),
                Flexible(
                  child: Text(
                    achievement.isEarned ? strings.earned : strings.pending,
                    textAlign: TextAlign.end,
                    style: _heading(colors.onPrimaryContainer, 13),
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, thickness: 1, color: colors.outlineVariant),
      ],
    );
  }
}

String _groupTypeLabel(BuildContext context, AchievementGroupType type) {
  final l10n = AppLocalizations.of(context);
  return switch (type) {
    AchievementGroupType.family => l10n.profileTabFamily,
    AchievementGroupType.community => l10n.navCommunity,
  };
}

TextStyle _heading(Color color, double size) => TextStyle(
  fontFamily: 'Inter',
  fontWeight: FontWeight.w700,
  fontSize: size,
  color: color,
);

TextStyle _detail(Color color) =>
    TextStyle(fontFamily: 'Inter', fontSize: 12, color: color);
