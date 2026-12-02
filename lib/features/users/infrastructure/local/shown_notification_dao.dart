import 'package:ecomind_parents/core/app_database.dart';
import 'package:sqflite/sqflite.dart';

class ShownNotificationDao {
  final AppDatabase appDatabase;
  const new({required this.appDatabase});

  // One row per account: the id of the row is the account id
  Future<int?> getLastShownId(int accountId) async {
    Database database = await appDatabase.database;
    List<Map<String, Object?>> maps = await database.query(
      'shown_notification',
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    return maps.isEmpty ? null : maps.first['last_shown_id'] as int;
  }

  Future<void> saveLastShownId(int accountId, int notificationId) async {
    Database database = await appDatabase.database;
    await database.insert('shown_notification', {
      'account_id': accountId,
      'last_shown_id': notificationId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
