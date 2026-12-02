import 'package:ecomind_parents/features/users/presentation/achievements/achievement_routes.dart';

import 'dart:async';

import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/learning/presentation/learning_page.dart';
import 'package:ecomind_parents/features/monetization/domain/equipped_cosmetics.dart';
import 'package:ecomind_parents/features/monetization/presentation/equipped_avatar.dart';
import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/core/widgets/text_link.dart';
import 'package:ecomind_parents/features/iam/domain/social_role.dart';
import 'package:ecomind_parents/features/iam/presentation/sign_in/sign_in_page.dart';
import 'package:ecomind_parents/features/iam/presentation/sign_in/sign_in_view_model.dart';
import 'package:ecomind_parents/features/iam/presentation/terms/terms_page.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/invitation_code.dart';
import 'package:ecomind_parents/features/users/domain/user_profile.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_catalog_page.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_catalog_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_detail_page.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_detail_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/edit_profile/edit_profile_page.dart';
import 'package:ecomind_parents/features/users/presentation/edit_profile/edit_profile_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/commitment/commitment_page.dart';
import 'package:ecomind_parents/features/users/presentation/commitment/commitment_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/profile/commitment_card.dart';
import 'package:ecomind_parents/features/users/presentation/profile/medals_section.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_state.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_stat.dart';
import 'package:ecomind_parents/features/users/presentation/family/create_family/create_family_page.dart';
import 'package:ecomind_parents/features/users/presentation/family/family_tab_content.dart';
import 'package:ecomind_parents/features/users/presentation/friends/friends_tab_content.dart';
import 'package:ecomind_parents/features/users/presentation/report/weekly_report_card.dart';
import 'package:ecomind_parents/features/users/presentation/report/weekly_report_page.dart';
import 'package:ecomind_parents/features/users/presentation/report/weekly_report_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/family/family_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_view_model.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ProfilePage extends StatefulWidget {
  final ProfileViewModel viewModel;
  final FamilyViewModel familyViewModel;
  final WeeklyReportViewModel weeklyReportViewModel;
  const new({
    super.key,
    required this.viewModel,
    required this.familyViewModel,
    required this.weeklyReportViewModel,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AchievementCatalogViewModel? _catalog;
  AchievementDetailViewModel? _detail;
  bool _signingOut = false;

  void _openCatalog() {
    if (_catalog != null) return;
    final catalog = getIt<AchievementCatalogViewModel>();
    setState(() => _catalog = catalog);
    catalog.addListener(_onAchievementChanged);
    unawaited(catalog.load());
  }

  void _openDetail(Achievement selected) {
    if (_detail != null) return;
    final detail = getIt<AchievementDetailViewModel>(param1: selected);
    setState(() => _detail = detail);
    detail.addListener(_onAchievementChanged);
    unawaited(detail.load());
  }

  void _onAchievementChanged() {
    if (_detail?.state.error == UsersError.sessionExpired ||
        _catalog?.state.error == UsersError.sessionExpired) {
      unawaited(_signOut());
    }
  }

  void _backFromAchievements() {
    if (_detail case final detail?) {
      setState(() => _detail = null);
      detail.dispose();
    } else if (_catalog case final catalog?) {
      setState(() => _catalog = null);
      catalog.dispose();
    }
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    await widget.viewModel.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => SignInPage(viewModel: getIt<SignInViewModel>()),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _detail?.dispose();
    _catalog?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_signingOut) {
      return Center(
        child: CircularProgressIndicator(
          semanticsLabel: AppLocalizations.of(context).loading,
        ),
      );
    }
    final catalog = _catalog;
    final detail = _detail;
    final isShowingAchievements =
        catalog != null && TickerMode.valuesOf(context).enabled;

    // Keep the catalog mounted behind its detail and let the main shell own the bars.
    return PopScope(
      canPop: !isShowingAchievements,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isShowingAchievements) _backFromAchievements();
      },
      child: IndexedStack(
        sizing: StackFit.expand,
        index: detail != null
            ? 2
            : catalog != null
            ? 1
            : 0,
        children: [
          _ProfileContent(
            viewModel: widget.viewModel,
            familyViewModel: widget.familyViewModel,
            weeklyReportViewModel: widget.weeklyReportViewModel,
            onOpenCatalog: _openCatalog,
            onSignOut: _signOut,
          ),
          if (catalog != null)
            AchievementCatalogPage(
              viewModel: catalog,
              onOpenDetail: _openDetail,
            ),
          if (detail != null)
            AchievementDetailPage(
              viewModel: detail,
              onShare: (item) => openAchievementShare(context, item, _signOut),
            ),
        ],
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final ProfileViewModel viewModel;
  final FamilyViewModel familyViewModel;
  final WeeklyReportViewModel weeklyReportViewModel;
  final VoidCallback onOpenCatalog;
  final VoidCallback onSignOut;

  const new({
    required this.viewModel,
    required this.familyViewModel,
    required this.weeklyReportViewModel,
    required this.onOpenCatalog,
    required this.onSignOut,
  });

  void openWeeklyReport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            WeeklyReportPage(viewModel: weeklyReportViewModel),
      ),
    );
  }

  // Opens the share sheet of the system with the data shown in the header.
  // The gems are left out, as in the profile a friend sees.
  Future<void> shareProfile(
    BuildContext buttonContext,
    UserProfile profile,
  ) async {
    final l10n = AppLocalizations.of(buttonContext);
    final role = profile.socialRole == SocialRole.parent
        ? l10n.roleParent
        : l10n.roleStudent;
    final code = profile.invitationCode;
    final lines = [
      l10n.profileShareText(
        profile.name,
        role,
        profile.streak,
        profile.ecopoints,
      ),
      // Without a code the profile is still shared, only without the invitation
      if (code != null) l10n.profileShareCode(InvitationCode.display(code)),
    ];
    final box = buttonContext.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: lines.join('\n'),
        subject: l10n.profileShareSubject,
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  Future<void> openEditProfile(
    BuildContext context,
    UserProfile profile,
  ) async {
    final UserProfile? updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(
          viewModel: getIt<EditProfileViewModel>(),
          profile: profile,
        ),
      ),
    );
    if (updated != null) {
      viewModel.onProfileUpdated(updated);
    }
  }

  // Add (frame 05) or edit (frame 06) the personal commitment
  Future<void> openCommitment(BuildContext context, String? commitment) async {
    final String? saved = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CommitmentPage(
          viewModel: getIt<CommitmentViewModel>(),
          commitment: commitment,
        ),
      ),
    );
    if (saved != null) {
      viewModel.onCommitmentSaved(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final state = viewModel.state;
        final profile = state.profile;

        if (profile == null) {
          if (state.errorMessage != null) {
            return _ProfileError(onRetry: viewModel.loadProfile);
          }
          return Center(
            child: CircularProgressIndicator(
              semanticsLabel: AppLocalizations.of(context).loading,
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _ProfileHeader(
                profile: profile,
                equippedCosmetics: state.equippedCosmetics,
                onEdit: () => openEditProfile(context, profile),
                onShare: (buttonContext) =>
                    shareProfile(buttonContext, profile),
                onFavorites: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LearningPage(favoritesOnly: true),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _ProfileTabs(
                selected: state.selectedTab,
                onSelected: viewModel.selectTab,
              ),
              const SizedBox(height: 16),
              switch (state.selectedTab) {
                // Parent (frame 24): weekly report, commitment and medals.
                // Student (frame 01): commitment and medals.
                ProfileTab.profile => Column(
                  children: [
                    if (profile.socialRole == SocialRole.parent) ...[
                      WeeklyReportCard(
                        viewModel: weeklyReportViewModel,
                        onViewReport: () => openWeeklyReport(context),
                        onCreateFamily: () =>
                            CreateFamilyPage.open(context, familyViewModel),
                      ),
                      const SizedBox(height: 16),
                    ],
                    CommitmentCard(
                      commitment: state.commitment,
                      onAdd: () => openCommitment(context, null),
                      onEdit: () => openCommitment(context, state.commitment),
                    ),
                    const SizedBox(height: 16),
                    MedalsSection(
                      achievements: state.achievements,
                      isLoading: state.isLoadingAchievements,
                      failed: state.achievementsFailed,
                      onViewAll: onOpenCatalog,
                    ),
                    const SizedBox(height: 16),
                    TextLink(
                      text: AppLocalizations.of(context).termsTitle,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TermsPage(),
                        ),
                      ),
                    ),
                    _SignOutButton(onPressed: onSignOut),
                  ],
                ),
                ProfileTab.friends => const FriendsTabContent(),
                ProfileTab.family => FamilyTabContent(
                  viewModel: familyViewModel,
                  canManage: profile.socialRole == SocialRole.parent,
                ),
              },
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

// Part shared by the three tabs: title, avatar, name, role, statistics and actions
class _ProfileHeader extends StatelessWidget {
  const new({
    required this.profile,
    required this.equippedCosmetics,
    required this.onEdit,
    required this.onShare,
    required this.onFavorites,
  });
  final UserProfile profile;
  final EquippedCosmetics equippedCosmetics;
  final VoidCallback onEdit;
  // Gets the context of the button, so the share sheet opens next to it on tablets
  final ValueChanged<BuildContext> onShare;
  final VoidCallback onFavorites;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.profileTitle,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: colorScheme.primary,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onEdit,
                child: Text(
                  l10n.profileEdit,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        EquippedAvatar(
          name: profile.name,
          avatarImageReference: profile.avatarImageReference,
          equipped: equippedCosmetics,
        ),
        const SizedBox(height: 8),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 24,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          profile.socialRole == SocialRole.parent
              ? l10n.roleParent
              : l10n.roleStudent,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ProfileStat(
                value: profile.streak,
                label: l10n.profileStatStreak,
              ),
            ),
            Expanded(
              child: ProfileStat(
                value: profile.ecopoints,
                label: l10n.profileStatEcopoints,
              ),
            ),
            Expanded(
              child: ProfileStat(
                value: profile.gemBalance,
                label: l10n.profileStatGems,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Builder(
                  builder: (buttonContext) => PillButton(
                    text: l10n.profileShare,
                    onPressed: () => onShare(buttonContext),
                  ),
                ),
              ),
              Expanded(
                child: PillButton(
                  text: l10n.profileFavorites,
                  onPressed: onFavorites,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Profile / Friends / Family, drawn with the Material segmented button
class _ProfileTabs extends StatelessWidget {
  const new({required this.selected, required this.onSelected});
  final ProfileTab selected;
  final ValueChanged<ProfileTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ProfileTab>(
        segments: [
          ButtonSegment(
            value: ProfileTab.profile,
            label: Text(l10n.profileTabProfile, maxLines: 1),
          ),
          ButtonSegment(
            value: ProfileTab.friends,
            label: Text(l10n.profileTabFriends, maxLines: 1),
          ),
          ButtonSegment(
            value: ProfileTab.family,
            label: Text(l10n.profileTabFamily, maxLines: 1),
          ),
        ],
        selected: {selected},
        onSelectionChanged: (selection) => onSelected(selection.first),
        showSelectedIcon: false,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outlineVariant),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Inter', fontSize: 12),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colorScheme.surfaceContainerLow,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// Red text action, the same component as "Remove member" in the family frames
class _SignOutButton extends StatelessWidget {
  const new({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: TextButton(
        onPressed: onPressed,
        child: Text(
          AppLocalizations.of(context).signOut,
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ),
    );
  }
}

// Shown when the profile could not be loaded; the button requests it again
class _ProfileError extends StatelessWidget {
  const new({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Semantics(
        liveRegion: true,
        child: Column(
          children: [
            const SizedBox(height: 64),
            Text(
              l10n.profileErrorTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                fontSize: 19,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.profileErrorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            PillButton(text: l10n.profileTryAgain, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
