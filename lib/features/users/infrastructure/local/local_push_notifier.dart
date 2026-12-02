import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/domain/app_notification.dart';
import 'package:ecomind_parents/features/users/domain/push_notifier.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Alerts of the phone with flutter_local_notifications. Same channel as the
// student app: one channel, "ecomind_notifications", with default importance.
class LocalPushNotifier implements PushNotifier {
  static const String _channelId = 'ecomind_notifications';

  final FlutterLocalNotificationsPlugin plugin;

  final SessionRepository sessions;

  new({required this.plugin, required this.sessions});

  Future<bool?>? _initialization;

  // The plugin is started the first time it is used; tapping an alert opens the app
  Future<void> _initialize() {
    return _initialization ??= plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // The permission is asked by requestPermission, not when starting
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<void> requestPermission() async {
    if (kIsWeb) {
      return;
    }
    await _initialize();
    // Android shows the dialog only from version 13 and until the parent answers
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final locale = WidgetsBinding.instance.platformDispatcher.locale;
      final l10n = lookupAppLocalizations(_localeOf(locale.languageCode));
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          _channelId,
          l10n.notificationsChannelName,
          description: l10n.notificationsChannelDescription,
          importance: Importance.defaultImportance,
        ),
      );
      await android.requestNotificationsPermission();
    }
    await plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  @override
  Future<bool> show(
    AppNotification notification,
    String languageTag,
    Session session,
  ) async {
    if (kIsWeb) {
      return true;
    }
    await _initialize();

    // Without the permission the alert is skipped, so a denied permission
    // never breaks the bell or the inbox
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null && await android.areNotificationsEnabled() != true) {
      return true;
    }

    final l10n = lookupAppLocalizations(_localeOf(languageTag));
    if (!session.matches(await sessions.getSession())) return false;
    try {
      await plugin.show(
        id: notification.id,
        title: notification.title,
        body: notification.message,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            l10n.notificationsChannelName,
            channelDescription: l10n.notificationsChannelDescription,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            styleInformation: BigTextStyleInformation(notification.message),
            autoCancel: true,
            onlyAlertOnce: true,
            visibility: NotificationVisibility.private,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
      return true;
    } on PlatformException {
      return false;
    }
  }

  // Same rule as the ARB files: Spanish uses es_419 and the rest English
  Locale _localeOf(String languageTag) {
    return languageTag.startsWith('es')
        ? const Locale('es', '419')
        : const Locale('en');
  }
}
