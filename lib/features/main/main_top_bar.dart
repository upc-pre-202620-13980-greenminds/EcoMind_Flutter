import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/core/widgets/eco_top_bar.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/app_preferences_view_model.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_page.dart';
import 'package:ecomind_parents/features/iam/presentation/settings/settings_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/notification_preferences/notification_preferences_page.dart';
import 'package:ecomind_parents/features/users/presentation/notification_preferences/notification_preferences_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/notifications/notifications_page.dart';
import 'package:ecomind_parents/features/users/presentation/notifications/notifications_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/profile/profile_view_model.dart';
import 'package:flutter/material.dart';

// EcoTopBar with the balances and the unread notifications of the parent;
// used by the tabs and the secondary screens
class MainTopBar extends StatelessWidget {
  const new({
    super.key,
    this.isInsideInbox = false,
    this.isInsideSettings = false,
  });
  // True in the inbox and its preferences: the bell must not open another inbox
  final bool isInsideInbox;
  final bool isInsideSettings;

  void openNotifications(
    BuildContext context,
    NotificationsViewModel viewModel,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsPage(viewModel: viewModel),
      ),
    );
  }

  void openSettings(
    BuildContext context,
    NotificationsViewModel notificationsViewModel,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsPage(
          viewModel: getIt<SettingsViewModel>(),
          preferences: getIt<AppPreferencesViewModel>(),
          onOpenNotificationPreferences: (context) =>
              openNotificationPreferences(context, notificationsViewModel),
        ),
      ),
    );
  }

  Future<void> openNotificationPreferences(
    BuildContext context,
    NotificationsViewModel notificationsViewModel,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationPreferencesPage(
          viewModel: getIt<NotificationPreferencesViewModel>(),
          isInsideSettings: true,
        ),
      ),
    );
    // The categories may have changed, so the bell counts again
    notificationsViewModel.reload();
  }

  @override
  Widget build(BuildContext context) {
    final profileViewModel = getIt<ProfileViewModel>();
    final notificationsViewModel = getIt<NotificationsViewModel>();

    return ListenableBuilder(
      listenable: Listenable.merge([profileViewModel, notificationsViewModel]),
      builder: (context, child) {
        final profile = profileViewModel.state.profile;
        return EcoTopBar(
          gemBalance: profile?.gemBalance,
          streak: profile?.streak,
          // Only the unread notifications that pass the preferences of the parent
          unreadNotifications: notificationsViewModel.state.unreadCount,
          onNotificationsTap: isInsideInbox
              ? null
              : () => openNotifications(context, notificationsViewModel),
          onSettingsTap: isInsideSettings
              ? null
              : () => openSettings(context, notificationsViewModel),
        );
      },
    );
  }
}
