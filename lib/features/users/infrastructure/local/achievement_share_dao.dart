import 'dart:math';

import 'package:ecomind_parents/core/app_database.dart';
import 'package:ecomind_parents/features/users/domain/achievement_share.dart';
import 'package:sqflite/sqflite.dart';

class AchievementShareDao {
  const AchievementShareDao(this.appDatabase);

  final AppDatabase appDatabase;

  static const _table = 'achievement_share_request';

  Future<AchievementShareRequest?> find(int accountId, String awardId) async {
    final db = await appDatabase.database;
    return _find(db, accountId, awardId);
  }

  Future<AchievementShareRequest> getOrCreate(
    int accountId,
    String awardId,
    int communityId,
  ) async {
    final db = await appDatabase.database;
    return db.transaction((tx) async {
      final existing = await _find(tx, accountId, awardId);
      if (existing != null) return existing;
      final requestId = _uuid();
      await tx.insert(_table, {
        'account_id': accountId,
        'award_id': awardId,
        'community_id': communityId,
        'request_id': requestId,
      });
      return (requestId: requestId, awardId: awardId, communityId: communityId);
    });
  }

  Future<void> discard(int accountId, AchievementShareRequest request) async {
    final db = await appDatabase.database;
    await db.delete(
      _table,
      where: 'account_id = ? AND award_id = ? AND request_id = ?',
      whereArgs: [accountId, request.awardId, request.requestId],
    );
  }

  Future<AchievementShareRequest?> _find(
    DatabaseExecutor db,
    int accountId,
    String awardId,
  ) async {
    final rows = await db.query(
      _table,
      where: 'account_id = ? AND award_id = ?',
      whereArgs: [accountId, awardId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return (
      requestId: row['request_id'] as String,
      awardId: awardId,
      communityId: row['community_id'] as int,
    );
  }

  String _uuid() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final value = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return [
      value.substring(0, 8),
      value.substring(8, 12),
      value.substring(12, 16),
      value.substring(16, 20),
      value.substring(20),
    ].join('-');
  }
}
