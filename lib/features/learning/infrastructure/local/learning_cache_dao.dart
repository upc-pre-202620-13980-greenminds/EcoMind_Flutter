import 'dart:convert';
import 'dart:typed_data';

import 'package:ecomind_parents/core/app_database.dart';
import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:sqflite/sqflite.dart';

class PendingFavorite {
  const PendingFavorite(this.id, this.desired);
  final int id;
  final bool desired;
}

class LearningCacheDao {
  const LearningCacheDao({required this.database});
  final AppDatabase database;

  Future<List<EducationalMaterial>> all(int accountId) async {
    final rows = await (await database.database).query(
      'learning_material',
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    return rows.map(_material).toList();
  }

  Future<EducationalMaterial?> get(int accountId, int id) async {
    final rows = await (await database.database).query(
      'learning_material',
      where: 'account_id = ? and material_id = ?',
      whereArgs: [accountId, id],
    );
    return rows.isEmpty ? null : _material(rows.first);
  }

  EducationalMaterial _material(Map<String, Object?> row) {
    final data = jsonDecode(row['data']! as String) as Map<String, dynamic>;
    data['favorite'] = row['favorite'] == 1;
    return EducationalMaterial.fromJson(data);
  }

  Future<void> saveAll(
    int accountId,
    List<EducationalMaterial> materials,
  ) async {
    final db = await database.database;
    await db.transaction((txn) async {
      final serverIds = materials.map((item) => item.id).toSet();
      final previous = await txn.query(
        'learning_material',
        columns: ['material_id'],
        where: 'account_id = ?',
        whereArgs: [accountId],
      );
      for (final row in previous) {
        final id = row['material_id']! as int;
        if (!serverIds.contains(id)) {
          await txn.delete(
            'learning_material',
            where: 'account_id = ? and material_id = ?',
            whereArgs: [accountId, id],
          );
          await txn.delete(
            'learning_pending_favorite',
            where: 'account_id = ? and material_id = ?',
            whereArgs: [accountId, id],
          );
        }
      }
      for (final material in materials) {
        await _save(txn, accountId, material);
      }
    });
  }

  Future<void> save(int accountId, EducationalMaterial material) async =>
      _save(await database.database, accountId, material);

  Future<void> _save(
    DatabaseExecutor db,
    int accountId,
    EducationalMaterial material,
  ) async {
    await db.rawInsert(
      'insert into learning_material '
      '(account_id, material_id, data, favorite) values (?, ?, ?, ?) '
      'on conflict(account_id, material_id) do update set '
      'data = excluded.data, favorite = excluded.favorite',
      [
        accountId,
        material.id,
        jsonEncode(material.toJson()),
        material.favorite ? 1 : 0,
      ],
    );
  }

  Future<void> viewed(int accountId, int id) async {
    await (await database.database).update(
      'learning_material',
      {'viewed_at': DateTime.now().millisecondsSinceEpoch},
      where: 'account_id = ? and material_id = ?',
      whereArgs: [accountId, id],
    );
  }

  Future<void> setFavorite(
    int accountId,
    int id,
    bool value, {
    bool pending = false,
  }) async {
    final db = await database.database;
    await db.transaction((txn) async {
      await txn.update(
        'learning_material',
        {'favorite': value ? 1 : 0},
        where: 'account_id = ? and material_id = ?',
        whereArgs: [accountId, id],
      );
      if (pending) {
        await txn.insert('learning_pending_favorite', {
          'account_id': accountId,
          'material_id': id,
          'desired': value ? 1 : 0,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<List<PendingFavorite>> pending(int accountId) async {
    final rows = await (await database.database).query(
      'learning_pending_favorite',
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    return rows
        .map(
          (row) =>
              PendingFavorite(row['material_id']! as int, row['desired'] == 1),
        )
        .toList();
  }

  Future<void> clearPending(int accountId, int id) async {
    await (await database.database).delete(
      'learning_pending_favorite',
      where: 'account_id = ? and material_id = ?',
      whereArgs: [accountId, id],
    );
  }

  Future<Uint8List?> image(int accountId, int id) async {
    final rows = await (await database.database).query(
      'learning_material',
      columns: ['image_data'],
      where: 'account_id = ? and material_id = ?',
      whereArgs: [accountId, id],
    );
    return rows.isEmpty ? null : rows.first['image_data'] as Uint8List?;
  }

  Future<void> saveImage(int accountId, int id, Uint8List bytes) async {
    await (await database.database).update(
      'learning_material',
      {'image_data': bytes},
      where: 'account_id = ? and material_id = ?',
      whereArgs: [accountId, id],
    );
  }

  Future<List<EducationalMaterial>> filtered(
    int accountId,
    LearningFilter filter,
  ) async {
    final db = await database.database;
    final rows = await db.query(
      'learning_material',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: filter.recentOnly ? 'viewed_at desc' : null,
    );
    final query = filter.query.trim().toLowerCase();
    final filtered = rows
        .where((row) {
          if (filter.recentOnly && row['viewed_at'] == null) return false;
          if (filter.favoritesOnly && row['favorite'] != 1) return false;
          final material = _material(row);
          return (filter.category == null ||
                  material.category == filter.category) &&
              (filter.materialType == null ||
                  material.materialType == filter.materialType) &&
              (filter.recommendedAge == null ||
                  material.recommendedAge == filter.recommendedAge) &&
              (filter.minDurationMinutes == null ||
                  material.durationMinutes >= filter.minDurationMinutes!) &&
              (filter.maxDurationMinutes == null ||
                  material.durationMinutes <= filter.maxDurationMinutes!) &&
              (query.isEmpty ||
                  material.title.toLowerCase().contains(query) ||
                  material.description.toLowerCase().contains(query));
        })
        .map(_material)
        .toList();
    if (!filter.recentOnly) {
      filtered.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    }
    return filtered;
  }
}
