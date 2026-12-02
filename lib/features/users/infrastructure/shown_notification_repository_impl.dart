import 'package:ecomind_parents/features/users/domain/shown_notification_repository.dart';
import 'package:ecomind_parents/features/users/infrastructure/local/shown_notification_dao.dart';

class ShownNotificationRepositoryImpl implements ShownNotificationRepository {
  final ShownNotificationDao dao;

  const new({required this.dao});

  @override
  Future<int?> getLastShownId(int accountId) => dao.getLastShownId(accountId);

  @override
  Future<void> saveLastShownId(int accountId, int notificationId) {
    return dao.saveLastShownId(accountId, notificationId);
  }
}
