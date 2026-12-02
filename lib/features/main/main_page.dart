import 'dart:async';

import 'package:ecomind_parents/features/gamification/progress/presentation/gamification_summary_page.dart';
import 'package:ecomind_parents/features/gamification/progress/presentation/gamification_summary_view_model.dart';
import 'package:ecomind_parents/features/gamification/rewards/presentation/reward_history_page.dart';
import 'package:ecomind_parents/features/gamification/rewards/presentation/reward_history_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/achievements/achievement_routes.dart';
import 'package:ecomind_parents/features/users/presentation/group_achievements/group_achievements_page.dart';
import 'package:ecomind_parents/features/users/presentation/group_achievements/group_achievements_view_model.dart';
import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/learning/presentation/tutorial_overlay.dart';
import 'package:ecomind_parents/features/gamification/infrastructure/ranking_repository.dart';
import 'package:ecomind_parents/features/gamification/presentation/ranking_page.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/iam/presentation/sign_in/sign_in_page.dart';
import 'package:ecomind_parents/features/iam/presentation/sign_in/sign_in_view_model.dart';
import 'package:ecomind_parents/features/main/main_top_bar.dart';
import 'package:ecomind_parents/features/monetization/presentation/store/store_page.dart';
import 'package:ecomind_parents/features/monetization/presentation/store/store_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quests_home_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_progress_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_progress_page.dart';
import 'package:ecomind_parents/features/quests/presentation/quests_home_page.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/family_api.dart';
import 'package:ecomind_parents/features/users/presentation/family/family_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/notifications/notifications_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_page.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/report/weekly_report_view_model.dart';
import 'package:ecomind_parents/features/community/infrastructure/community_repository.dart';
import 'package:ecomind_parents/features/community/presentation/community_home_page.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class MainPage extends StatefulWidget {
  const new({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with WidgetsBindingObserver {
  static const _rankingTabIndex = 1;
  static const _questsTabIndex = 2;
  static const _communityTabIndex = 4;
  int selectedIndex = _questsTabIndex;
  final visitedTabs = <int>{_questsTabIndex};

  final ProfileViewModel profileViewModel = getIt<ProfileViewModel>();
  final FamilyViewModel familyViewModel = getIt<FamilyViewModel>();
  final WeeklyReportViewModel weeklyReportViewModel =
      getIt<WeeklyReportViewModel>();
  final NotificationsViewModel notificationsViewModel =
      getIt<NotificationsViewModel>();
  final StoreViewModel storeViewModel = getIt<StoreViewModel>();
  String? loadedLanguageTag;
  Timer? _notificationRefresh;

  late final questsHomeViewModel = getIt<QuestsHomeViewModel>();
  late final questProgressViewModel = getIt<QuestProgressViewModel>();

  late final rankingRepository = RankingRepository(
    sessions: getIt<SessionRepository>(),
    families: getIt<FamilyApi>(),
  );

  late final communityRepository = getIt<CommunityRepository>();

  List<Widget> get pages => [
    StorePage(
      viewModel: storeViewModel,
      onBalanceChanged: profileViewModel.loadProfile,
    ),
    RankingPage(
      repository: rankingRepository,
      isActive: selectedIndex == _rankingTabIndex,
      onSignIn: _openSignIn,
      onOpenProgress: _openGamification,
      onChooseLocality: () => _selectTab(_communityTabIndex),
    ),
    QuestsHomePage(
      profile: profileViewModel,
      familyViewModel: familyViewModel,
      viewModel: questsHomeViewModel,
      isActive: selectedIndex == _questsTabIndex,
    ),
    QuestProgressPage(
      viewModel: questProgressViewModel,
      onRewardsChanged: profileViewModel.loadProfile,
      isActive: selectedIndex == 3,
    ),
    CommunityHomePage(
      repository: communityRepository,
      isActive: selectedIndex == _communityTabIndex,
    ),
    ProfilePage(
      viewModel: profileViewModel,
      familyViewModel: familyViewModel,
      weeklyReportViewModel: weeklyReportViewModel,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    profileViewModel.addListener(onProfileChanged);
    familyViewModel.addListener(onFamilyChanged);
    notificationsViewModel.addListener(onNotificationsChanged);
    profileViewModel.loadProfile();
    familyViewModel.loadFamily();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final languageTag = Localizations.localeOf(context).toLanguageTag();
    if (languageTag != loadedLanguageTag) {
      loadedLanguageTag = languageTag;
      unawaited(notificationsViewModel.loadNotifications(languageTag));
    }
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle == null || lifecycle == AppLifecycleState.resumed) {
      _startNotificationRefresh();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _notificationRefresh?.cancel();
      _notificationRefresh = null;
      return;
    }
    if (loadedLanguageTag == null) return;
    unawaited(notificationsViewModel.refresh());
    _startNotificationRefresh();
  }

  void _startNotificationRefresh() {
    _notificationRefresh ??= Timer.periodic(const Duration(seconds: 30), (_) {
      unawaited(notificationsViewModel.refresh());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationRefresh?.cancel();
    notificationsViewModel.stop();
    profileViewModel.removeListener(onProfileChanged);
    familyViewModel.removeListener(onFamilyChanged);
    notificationsViewModel.removeListener(onNotificationsChanged);
    questsHomeViewModel.dispose();
    questProgressViewModel.dispose();
    super.dispose();
  }

  void onFamilyChanged() {
    if (!familyViewModel.state.isLoading) {
      questsHomeViewModel.feature?.familyPlans.invalidateViews();
      weeklyReportViewModel.loadReport(familyViewModel.state.family);
    }
  }

  void onNotificationsChanged() {
    final tab = notificationsViewModel.takeRequestedTab();
    if (tab != null && mounted) {
      _selectTab(tab.mainTabIndex);
    }
  }

  void _selectTab(int index) {
    setState(() {
      visitedTabs.add(index);
      selectedIndex = index;
    });
  }

  void onProfileChanged() {
    if (profileViewModel.state.isSessionExpired && mounted) {
      _openSignIn();
    }
  }

  void _openSignIn() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => SignInPage(viewModel: getIt<SignInViewModel>()),
      ),
      (route) => false,
    );
  }

  Future<void> _openGamification() async {
    final model = getIt<GamificationSummaryViewModel>();
    final route = MaterialPageRoute<void>(
      builder: (context) => GamificationSummaryPage(
        viewModel: model,
        topBar: const MainTopBar(),
        onSessionExpired: _openSignIn,
        onOpenCatalog: () => openAchievementCatalog(context, _openSignIn),
        onOpenRewards: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RewardHistoryPage(
              viewModel: getIt<RewardHistoryViewModel>(),
              onSessionExpired: _openSignIn,
            ),
          ),
        ),
        onOpenGroups: () => _openGroupAchievements(context),
      ),
    );
    await Navigator.of(context).push(route);
    await route.completed;
    model.dispose();
  }

  Future<void> _openGroupAchievements(BuildContext context) async {
    final model = getIt<GroupAchievementsViewModel>();
    final route = MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: GroupAchievementsPage(viewModel: model, onSignIn: _openSignIn),
        ),
      ),
    );
    await Navigator.of(context).push(route);
    await route.completed;
    model.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = pages;

    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const MainTopBar(),
                Expanded(
                  child: IndexedStack(
                    index: selectedIndex,
                    children: [
                      for (var index = 0; index < tabs.length; index++)
                        TickerMode(
                          enabled: index == selectedIndex,
                          child: visitedTabs.contains(index)
                              ? tabs[index]
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(
                height: 1,
                thickness: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: _selectTab,
                height: 62,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
                indicatorColor: Colors.transparent,
                backgroundColor: Theme.of(context).colorScheme.surface,
                destinations: [
                  navDestination('store', l10n.navStore, 41, 42),
                  navDestination('ranking', l10n.navRanking, 37, 36),
                  navDestination('main_menu', l10n.navMainMenu, 50, 50),
                  navDestination('progress', l10n.navProgress, 37, 36),
                  navDestination('community', l10n.navCommunity, 41, 40),
                  navDestination('profile', l10n.navProfile, 37, 38),
                ],
              ),
            ],
          ),
        ),
        const TutorialOverlay(),
      ],
    );
  }

  NavigationDestination navDestination(
    String name,
    String label,
    double width,
    double height,
  ) {
    return NavigationDestination(
      icon: Image.asset(
        'assets/images/ic_nav_${name}_inactive.png',
        width: width,
        height: height,
        excludeFromSemantics: true,
      ),
      selectedIcon: Image.asset(
        'assets/images/ic_nav_${name}_active.png',
        width: width,
        height: height,
        excludeFromSemantics: true,
      ),
      label: label,
      tooltip: label,
    );
  }
}
