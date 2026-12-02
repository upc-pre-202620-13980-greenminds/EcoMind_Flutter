import 'package:ecomind_parents/features/iam/domain/session.dart';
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
    String languageTag, {
    Session? expectedSession,
  }) async {
    final session = await sessionRepository.getSession();
    if (session == null ||
        (expectedSession != null &&
            (session.accountId != expectedSession.accountId ||
                session.accessToken != expectedSession.accessToken))) {
      return;
    }
    final newest = notifications.fold(
      0,
      (latest, notification) =>
          notification.id > latest ? notification.id : latest,
    );
    final lastShown = await shownRepository.getLastShownId(session.accountId);
    final current = await sessionRepository.getSession();
    if (current?.accountId != session.accountId ||
        current?.accessToken != session.accessToken) {
      return;
    }

    // An empty inbox also establishes a baseline so the first new alert can arrive.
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
