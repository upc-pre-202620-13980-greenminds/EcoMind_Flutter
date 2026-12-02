import 'package:ecomind_parents/core/app_database.dart';
import 'package:sqflite/sqflite.dart';

class CommunityLocalityDao {
  const CommunityLocalityDao(this.appDatabase);

  final AppDatabase appDatabase;

  Future<String?> getLocality(int accountId) async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'community_locality',
      columns: ['locality'],
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    return rows.isEmpty ? null : rows.first['locality'] as String;
  }

  Future<void> saveLocality(int accountId, String locality) async {
    final db = await appDatabase.database;
    await db.insert('community_locality', {
      'account_id': accountId,
      'locality': locality,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
