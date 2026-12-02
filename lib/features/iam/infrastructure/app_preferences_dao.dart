import 'package:ecomind_parents/core/app_database.dart';
import 'package:sqflite/sqflite.dart';

// A single row with the language and the theme of the device
class AppPreferencesDao {
  static const int _rowId = 1;

  final AppDatabase appDatabase;
  const new({required this.appDatabase});

  Future<Map<String, Object?>?> getRow() async {
    Database database = await appDatabase.database;
    List<Map<String, Object?>> maps = await database.query(
      'app_preferences',
      where: 'id = ?',
      whereArgs: [_rowId],
    );
    return maps.isEmpty ? null : maps.first;
  }

  Future<void> saveLanguage(String language) => _save({'language': language});

  Future<void> saveTheme(String theme) => _save({'theme': theme});

  // The row is created the first time; later only the changed column is updated
  Future<void> _save(Map<String, Object?> values) async {
    Database database = await appDatabase.database;
    await database.insert('app_preferences', {
      'id': _rowId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    await database.update(
      'app_preferences',
      values,
      where: 'id = ?',
      whereArgs: [_rowId],
    );
  }
}
