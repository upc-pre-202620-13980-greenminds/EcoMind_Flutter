// Keeps the id of the last notification shown as an alert, one per account,
// so two parents on the same phone do not mix their alerts
abstract class ShownNotificationRepository {
  Future<int?> getLastShownId(int accountId);
  Future<void> saveLastShownId(int accountId, int notificationId);
}
