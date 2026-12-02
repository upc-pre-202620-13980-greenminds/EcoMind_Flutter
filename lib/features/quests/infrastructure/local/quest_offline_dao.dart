import 'dart:convert';

import 'package:ecomind_parents/core/app_database.dart';
import 'package:sqflite/sqflite.dart';

/// One atomic snapshot per account, including the durable outbox.
class QuestOfflineDao {
  QuestOfflineDao(this.database);
  final AppDatabase database;

  Future<Map<String, dynamic>> read(int accountId) async {
    final db = await database.database;
    final rows = await db.query(
      'quest_offline',
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    return rows.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(rows.single['data'] as String) as Map<String, dynamic>;
  }

  Future<void> write(int accountId, Map<String, dynamic> data) async {
    final db = await database.database;
    await db.insert('quest_offline', {
      'account_id': accountId,
      'data': jsonEncode(data),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
