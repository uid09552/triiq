import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:triiq/data/db/app_database.dart';

/// Upgrades real old-schema database files step by step to the current
/// version (8) — what an app update does on a device holding an old cache.
void main() {
  late Directory dir;
  late String path;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    dir = await Directory.systemTemp.createTemp('triiq_migration');
    path = p.join(dir.path, 'old.db');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  /// The v1 schema: only the three original tables.
  Future<void> createV1() async {
    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE wellness (
              date TEXT PRIMARY KEY, ctl REAL, atl REAL, ctl_load REAL,
              atl_load REAL, ramp_rate REAL, raw TEXT NOT NULL,
              synced_at INTEGER NOT NULL)
          ''');
          await db.execute('''
            CREATE TABLE activities (
              id TEXT PRIMARY KEY, date TEXT NOT NULL, type TEXT, name TEXT,
              moving_time INTEGER, distance REAL, training_load INTEGER,
              raw TEXT NOT NULL, synced_at INTEGER NOT NULL)
          ''');
          await db.execute(
            'CREATE INDEX idx_activities_date ON activities(date)',
          );
          await db.execute('''
            CREATE TABLE sync_state (
              scope TEXT PRIMARY KEY, oldest_synced TEXT NOT NULL,
              newest_synced TEXT NOT NULL, last_synced_at INTEGER NOT NULL)
          ''');
          await db.insert('activities', {
            'id': 'a1',
            'date': '2024-05-01',
            'type': 'Run',
            'name': 'Old run',
            'raw': '{}',
            'synced_at': 1,
          });
          await db.insert('wellness', {
            'date': '2024-05-01',
            'ctl': 40.0,
            'raw': '{}',
            'synced_at': 1,
          });
          await db.insert('sync_state', {
            'scope': 'activities',
            'oldest_synced': '2024-01-01',
            'newest_synced': '2024-05-01',
            'last_synced_at': 1,
          });
        },
      ),
    );
    await db.close();
  }

  Future<Set<String>> tables(AppDatabase database) async {
    final db = await database.database;
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    return rows.map((r) => r['name'] as String).toSet();
  }

  test('a v1 database upgrades to v8 and keeps its data', () async {
    await createV1();

    final database = AppDatabase.atPath(path);
    final db = await database.database;
    expect(await db.getVersion(), 8);

    expect(
      await tables(database),
      containsAll(<String>[
        'wellness',
        'activities',
        'sync_state',
        'events',
        'plans',
        'plan_sessions',
        'activity_streams',
        'performance_curves',
        'knowledge_docs',
        'knowledge_sections',
        'pending_writes',
      ]),
    );

    // Rows written under v1 survive.
    expect((await db.query('activities')).single['name'], 'Old run');
    expect((await db.query('wellness')).single['ctl'], 40.0);
    expect((await db.query('sync_state')).single['scope'], 'activities');

    // v7's columns exist on the (v3-shaped) plan_sessions table.
    final cols = (await db.rawQuery('PRAGMA table_info(plan_sessions)'))
        .map((r) => r['name'])
        .toSet();
    expect(cols, containsAll(<String>['short_description', 'technique_focus']));

    await database.close();
  });

  test('upgrading an already-current database is a no-op', () async {
    final first = AppDatabase.atPath(path);
    await first.database;
    await first.close();

    final second = AppDatabase.atPath(path);
    final db = await second.database;
    expect(await db.getVersion(), 8);
    await second.close();
  });
}
