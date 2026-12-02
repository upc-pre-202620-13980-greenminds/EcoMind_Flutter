import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/domain/app_notification.dart';
import 'package:ecomind_parents/features/users/domain/shown_notification_repository.dart';

// What the parent already sees in the inbox is not shown again as an alert
class MarkNotificationsShownUseCase {
  final ShownNotificationRepository shownRepository;
  final SessionRepository sessionRepository;

  const new({required this.shownRepository, required this.sessionRepository});

  Future<void> execute(List<AppNotification> notifications) async {
    final session = await sessionRepository.getSession();
    if (session == null || notifications.isEmpty) {
      return;
    }
    final newest = notifications
        .map((notification) => notification.id)
        .reduce((a, b) => a > b ? a : b);
    final lastShown = await shownRepository.getLastShownId(session.accountId);
    if (lastShown == null || newest > lastShown) {
      await shownRepository.saveLastShownId(session.accountId, newest);
    }
  }
}
