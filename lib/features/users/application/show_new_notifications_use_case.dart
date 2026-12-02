import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/domain/app_notification.dart';
import 'package:ecomind_parents/features/users/domain/push_notifier.dart';
import 'package:ecomind_parents/features/users/domain/shown_notification_repository.dart';

// Runs each time the bell reads the notifications, as in the student app.
// The list arrives already filtered by the preferences of the parent.
class ShowNewNotificationsUseCase {
  final PushNotifier pushNotifier;
  final ShownNotificationRepository shownRepository;
  final SessionRepository sessionRepository;

  const new({
    required this.pushNotifier,
    required this.shownRepository,
    required this.sessionRepository,
  });

  Future<void> execute(
    List<AppNotification> notifications,
    String languageTag,
  ) async {
    final session = await sessionRepository.getSession();
    if (session == null || notifications.isEmpty) {
      return;
    }
    final newest = notifications
        .map((notification) => notification.id)
        .reduce((a, b) => a > b ? a : b);
    final lastShown = await shownRepository.getLastShownId(session.accountId);

    // The first time nothing is shown, so an old inbox does not fill the phone with alerts
    if (lastShown != null) {
      for (final notification in notifications) {
        if (!notification.isRead && notification.id > lastShown) {
          await pushNotifier.show(notification, languageTag);
        }
      }
    }
    if (lastShown == null || newest > lastShown) {
      await shownRepository.saveLastShownId(session.accountId, newest);
    }
  }
}
