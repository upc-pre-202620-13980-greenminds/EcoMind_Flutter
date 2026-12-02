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
        (expectedSession != null && !expectedSession.matches(session))) {
      return;
    }
    var newest = 0;
    for (final notification in notifications) {
      if (notification.id > newest) newest = notification.id;
    }
    final lastShown = await shownRepository.getLastShownId(session.accountId);
    var checkpoint = lastShown;
    if (lastShown != null) {
      final pending =
          notifications
              .where((item) => !item.isRead && item.id > lastShown)
              .toList()
            ..sort((first, second) => first.id.compareTo(second.id));
      for (final notification in pending) {
        if (!session.matches(await sessionRepository.getSession())) return;
        final handled = await pushNotifier.show(
          notification,
          languageTag,
          session,
        );
        if (!handled) return;
        await shownRepository.saveLastShownId(
          session.accountId,
          notification.id,
        );
        checkpoint = notification.id;
      }
    }
    // An empty first inbox establishes a baseline for the next alert.
    if ((checkpoint == null || newest > checkpoint) &&
        session.matches(await sessionRepository.getSession())) {
      await shownRepository.saveLastShownId(session.accountId, newest);
    }
  }
}
