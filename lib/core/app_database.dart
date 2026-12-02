import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final path = join(await getDatabasesPath(), 'ecomind_parents.db');

    return openDatabase(
      path,
      version: 8,
      onCreate: (db, version) async {
        // A single row with the session of the signed in user
        await db.execute(
          'create table session ('
          'id integer primary key, '
          'access_token text not null, '
          'expires_at text not null, '
          'account_id integer not null)',
        );
        // The backend does not store these preferences, so they live on the device
        await db.execute(
          'create table notification_preferences ('
          'id integer primary key, '
          'achievements integer not null, '
          'weekly_summary integer not null, '
          'community_events integer not null, '
          'community_activity integer not null, '
          'new_quests integer not null default 1, '
          'learning_reminders integer not null default 1)',
        );
        await _createCommitmentTable(db);
        await _createLearningTables(db);
        await _createQuestTables(db);
        await _createAchievementShareTable(db);
        await _createCommunityLocalityTable(db);
        await _createAppPreferencesTable(db);
        await _createShownNotificationTable(db);
      },
      // A phone that already had version 1 keeps its session and preferences
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'alter table notification_preferences '
            'add column new_quests integer not null default 1',
          );
          await db.execute(
            'alter table notification_preferences '
            'add column learning_reminders integer not null default 1',
          );
          await _createCommitmentTable(db);
        }
        if (oldVersion < 3) {
          await _createLearningTables(db);
        }
        if (oldVersion < 5) {
          // Version 4 preview builds could have either table.
          await _createQuestTables(db);
          await _createAchievementShareTable(db);
        }
        if (oldVersion < 8) {
          await _createCommunityLocalityTable(db);
          await _createAppPreferencesTable(db);
          await _createShownNotificationTable(db);
        }
      },
    );
  }

  // The backend has no route for the personal commitment (HU-006), so it stays on the device.
  // One row per user: the id of the row is the account id.
  Future<void> _createCommitmentTable(Database db) async {
    await db.execute(
      'create table personal_commitment ('
      'id integer primary key, '
      'text text not null)',
    );
  }

  // Null language follows the phone; the theme starts as "system"
  Future<void> _createAppPreferencesTable(Database db) async {
    await db.execute(
      'create table if not exists app_preferences ('
      'id integer primary key, '
      'language text, '
      "theme text not null default 'system')",
    );
  }

  // One row per account with the id of the last notification shown as an alert
  Future<void> _createShownNotificationTable(Database db) async {
    await db.execute(
      'create table if not exists shown_notification ('
      'account_id integer primary key, '
      'last_shown_id integer not null)',
    );
  }

  Future<void> _createQuestTables(Database db) async {
    await db.execute(
      'create table if not exists quest_offline ('
      'account_id integer primary key, data text not null)',
    );
  }

  Future<void> _createCommunityLocalityTable(Database db) async {
    await db.execute(
      'create table if not exists community_locality ('
      'account_id integer primary key, locality text not null)',
    );
  }

  Future<void> _createAchievementShareTable(Database db) async {
    await db.execute(
      'create table if not exists achievement_share_request ('
      'account_id integer not null, award_id text not null, '
      'community_id integer not null, request_id text not null, '
      'primary key (account_id, award_id))',
    );
  }

  Future<void> _createLearningTables(Database db) async {
    await db.execute(
      'create table learning_material ('
      'account_id integer not null, material_id integer not null, '
      'data text not null, favorite integer not null, viewed_at integer, '
      'image_data blob, primary key (account_id, material_id))',
    );
    await db.execute(
      'create table learning_pending_favorite ('
      'account_id integer not null, material_id integer not null, '
      'desired integer not null, primary key (account_id, material_id))',
    );
  }
}
