import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../diagnostics/error_log.dart';

/// Local SQLite cache of data fetched from Intervals.icu.
///
/// Storage location: on Windows the database file lives at `./triiq.db`,
/// relative to the process's current working directory, so it's easy to
/// find/inspect during development. Android has no meaningful "current
/// directory", so it falls back to the app's documents directory instead.
/// Web isn't supported — sqflite needs a separate wasm-backed
/// implementation there.
class AppDatabase {
  AppDatabase._({String? path}) : _overridePath = path;

  /// The database the app uses.
  static final AppDatabase instance = AppDatabase._();

  /// A database at an explicit [path], for tests and tooling that must not
  /// touch the real cache. Each call is an independent handle.
  factory AppDatabase.atPath(String path) => AppDatabase._(path: path);

  /// The schema version [_open] creates or upgrades to.
  static const schemaVersion = 8;

  String? _overridePath;

  Database? _db;

  /// An [_open] that has not finished yet, shared by concurrent callers.
  Future<Database>? _opening;

  /// When a caller last asked for the handle: every repository call starts
  /// with it, so a stretch without one means no read chain is running.
  final _lastUse = Stopwatch()..start();

  Future<Database> get database async {
    _lastUse.reset();
    final db = _db;
    if (db != null) return db;
    return _opening ??= _openAndStore();
  }

  Future<Database> _openAndStore() async {
    try {
      return _db = await _open();
    } finally {
      _opening = null;
    }
  }

  /// Waits until the handle is open and nothing has asked for it for
  /// [quiet] (at most [limit]), so a test can close and delete it without
  /// cutting off a widget's background reads: they would fail with "database
  /// has already been closed" or a disk I/O error after the test completed.
  @visibleForTesting
  Future<void> quiesce({
    Duration quiet = const Duration(milliseconds: 60),
    Duration limit = const Duration(seconds: 3),
  }) async {
    if (_db == null && _opening == null) return;
    final deadline = Stopwatch()..start();
    while (deadline.elapsed < limit) {
      final pending = _opening;
      if (pending != null) {
        try {
          await pending;
        } catch (caughtError, caughtStack) {
          logCaught('app_database', caughtError, caughtStack);
          return;
        }
        continue;
      }
      // A read queued earlier runs before this one: when it returns, what
      // was already asked of the handle has finished.
      try {
        await _db?.rawQuery('SELECT 1');
      } catch (caughtError, caughtStack) {
        logCaught('app_database', caughtError, caughtStack);
        return;
      }
      final idle = _lastUse.elapsed;
      if (idle >= quiet) return;
      await Future<void>.delayed(
        quiet - idle + const Duration(milliseconds: 5),
      );
    }
  }

  /// Points this database at [path] for the rest of a test, closing any open
  /// handle. Lets tests that go through the shared [instance] (via the
  /// repositories' defaults) run against a throwaway file instead of the
  /// `triiq.db` in the working directory. Undo with [resetTestPath].
  @visibleForTesting
  Future<void> useTestPath(String path) async {
    await close();
    _overridePath = path;
  }

  @visibleForTesting
  Future<void> resetTestPath() async {
    await close();
    _overridePath = null;
  }

  /// Removes every row of every table, keeping the schema — the "delete all
  /// my data" action. Returns the number of tables emptied.
  Future<int> eraseAll() async {
    final db = await database;
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' AND name != 'android_metadata'",
    );
    await db.transaction((txn) async {
      for (final t in tables) {
        await txn.delete('"${t['name']}"');
      }
    });
    // DELETE only marks pages free: the old rows stay readable in the file
    // (and in the write-ahead log) until reused. Flush the log and rebuild
    // the file so erased data is really gone.
    try {
      await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
    } catch (caughtError, caughtStack) {
      logCaught('app_database', caughtError, caughtStack);
      // Not in WAL mode: nothing to flush.
    }
    await db.execute('VACUUM');
    return tables.length;
  }

  /// Releases the underlying handle. Mainly for tests, so a temp database
  /// file can be deleted afterwards.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<Database> _open() async {
    if (kIsWeb) {
      throw UnsupportedError(
        'Local SQLite storage is not supported on web yet.',
      );
    }

    // Desktop has no sqflite implementation of its own; the FFI factory
    // backed by the bundled sqlite3 native library (sqlite3_flutter_libs)
    // provides one. Android ships its own and must not be overridden.
    if (Platform.isWindows) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final path = await _resolvePath();

    return openDatabase(
      path,
      version: schemaVersion,
      onUpgrade: (db, oldVersion, newVersion) async {
        // v2 added planned calendar entries. Existing caches only held what
        // already happened, so the table is simply created empty and filled
        // by the next sync.
        if (oldVersion < 2) {
          await db.execute(_createEventsTable);
          await db.execute(_createEventsDateIndex);
        }
        // v3 added training plans. Nothing to migrate: the tables start empty.
        if (oldVersion < 3) {
          await db.execute(_createPlansTable);
          await db.execute(_createPlanSessionsTable);
          await db.execute(_createPlanSessionsPlanIndex);
        }
        // v4 cached activity streams for the session diagram, fetched on
        // demand: nothing to migrate.
        if (oldVersion < 4) {
          await db.execute(_createActivityStreamsTable);
        }
        // v5 cached performance curves, fetched when the Performance screen
        // opens: nothing to migrate.
        if (oldVersion < 5) {
          await db.execute(_createPerformanceCurvesTable);
        }
        // v6 added the knowledge library (athlete-imported coaching
        // documents): nothing to migrate, the tables start empty.
        if (oldVersion < 6) {
          await db.execute(_createKnowledgeDocsTable);
          await db.execute(_createKnowledgeSectionsTable);
          await db.execute(_createKnowledgeSectionsDocIndex);
        }
        // v7 added AI-authored session content: a short summary and a flag
        // for the plan engine's deterministic swim technique rotation.
        // Existing sessions get the column defaults, not a backfilled
        // summary — they keep showing their name alone until replaced. Runs
        // for any oldVersion < 7, including one that just created the table
        // fresh above (always in its original, v3 shape) a few lines up.
        if (oldVersion < 7) {
          await _addPlanSessionContentColumns(db);
        }
        // v8 added the offline write queue: nothing to migrate, it starts
        // empty.
        if (oldVersion < 8) {
          await db.execute(_createPendingWritesTable);
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE wellness (
            date TEXT PRIMARY KEY,
            ctl REAL,
            atl REAL,
            ctl_load REAL,
            atl_load REAL,
            ramp_rate REAL,
            raw TEXT NOT NULL,
            synced_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE activities (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            type TEXT,
            name TEXT,
            moving_time INTEGER,
            distance REAL,
            training_load INTEGER,
            raw TEXT NOT NULL,
            synced_at INTEGER NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_activities_date ON activities(date)',
        );
        await db.execute(_createEventsTable);
        await db.execute(_createEventsDateIndex);
        await db.execute(_createPlansTable);
        await db.execute(_createPlanSessionsTable);
        await db.execute(_createPlanSessionsPlanIndex);
        await _addPlanSessionContentColumns(db);
        await db.execute(_createActivityStreamsTable);
        await db.execute(_createPerformanceCurvesTable);
        await db.execute(_createKnowledgeDocsTable);
        await db.execute(_createKnowledgeSectionsTable);
        await db.execute(_createKnowledgeSectionsDocIndex);
        await db.execute(_createPendingWritesTable);
        await db.execute('''
          CREATE TABLE sync_state (
            scope TEXT PRIMARY KEY,
            oldest_synced TEXT NOT NULL,
            newest_synced TEXT NOT NULL,
            last_synced_at INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  /// Writes to Intervals.icu that could not be sent (offline) and wait to be
  /// replayed in order. `payload` is JSON; `status` is `pending` or `failed`.
  static const _createPendingWritesTable = '''
    CREATE TABLE pending_writes (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      kind TEXT NOT NULL,
      payload TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      attempts INTEGER NOT NULL DEFAULT 0,
      last_error TEXT,
      status TEXT NOT NULL DEFAULT 'pending'
    )
  ''';

  /// Planned calendar entries (workouts, races, notes). Kept as SQL
  /// constants so [_open]'s `onCreate` and `onUpgrade` cannot drift apart.
  static const _createEventsTable = '''
    CREATE TABLE events (
      id TEXT PRIMARY KEY,
      date TEXT NOT NULL,
      category TEXT,
      type TEXT,
      name TEXT,
      description TEXT,
      planned_load INTEGER,
      planned_time INTEGER,
      planned_distance REAL,
      indoor INTEGER NOT NULL DEFAULT 0,
      raw TEXT NOT NULL,
      synced_at INTEGER NOT NULL
    )
  ''';

  static const _createEventsDateIndex =
      'CREATE INDEX idx_events_date ON events(date)';

  /// A generated training plan. `meta` holds the per-week targets and limits
  /// as JSON — they are only ever read back whole.
  /// One activity's streams (time series) and intervals, as fetched from
  /// Intervals.icu when the athlete first opens its diagram.
  static const _createActivityStreamsTable = '''
    CREATE TABLE activity_streams (
      activity_id TEXT PRIMARY KEY,
      data TEXT NOT NULL,
      fetched_at INTEGER NOT NULL
    )
  ''';

  /// One sport/metric's duration curves (`ride|power`, …) as fetched from
  /// Intervals.icu, with the newest activity of that sport at the time —
  /// a newer one means the curves are stale.
  static const _createPerformanceCurvesTable = '''
    CREATE TABLE performance_curves (
      key TEXT PRIMARY KEY,
      data TEXT NOT NULL,
      newest_activity_id TEXT,
      fetched_at INTEGER NOT NULL
    )
  ''';

  static const _createPlansTable = '''
    CREATE TABLE plans (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      goal_type TEXT NOT NULL,
      sport TEXT NOT NULL,
      start_date TEXT NOT NULL,
      baseline_load REAL NOT NULL,
      status TEXT NOT NULL,
      meta TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )
  ''';

  /// One session of a plan, with the ids of the Intervals.icu event and
  /// device-calendar event it was written to (if it was).
  static const _createPlanSessionsTable = '''
    CREATE TABLE plan_sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      plan_id INTEGER NOT NULL,
      week_index INTEGER NOT NULL,
      date TEXT NOT NULL,
      slot TEXT NOT NULL,
      template_id TEXT NOT NULL,
      name TEXT NOT NULL,
      sport TEXT NOT NULL,
      minutes INTEGER NOT NULL,
      load INTEGER NOT NULL,
      low_minutes REAL NOT NULL,
      description TEXT NOT NULL,
      intervals_event_id TEXT,
      calendar_event_id TEXT,
      status TEXT NOT NULL
    )
  ''';

  static const _createPlanSessionsPlanIndex =
      'CREATE INDEX idx_plan_sessions_plan ON plan_sessions(plan_id)';

  /// v7's two new `plan_sessions` columns, added the same way whether the
  /// table was just created fresh (always in its original, v3 shape, above)
  /// or already existed from an earlier version.
  static Future<void> _addPlanSessionContentColumns(Database db) async {
    await db.execute(
      "ALTER TABLE plan_sessions ADD COLUMN short_description "
      "TEXT NOT NULL DEFAULT ''",
    );
    await db.execute(
      'ALTER TABLE plan_sessions ADD COLUMN technique_focus '
      'INTEGER NOT NULL DEFAULT 0',
    );
  }

  /// An athlete-imported coaching document (Markdown/text) — agent-only
  /// reference material, never read by the plan engine.
  static const _createKnowledgeDocsTable = '''
    CREATE TABLE knowledge_docs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      file_name TEXT NOT NULL,
      imported_at INTEGER NOT NULL,
      enabled INTEGER NOT NULL DEFAULT 1,
      byte_size INTEGER NOT NULL
    )
  ''';

  /// One heading-delimited section of an imported document, split at
  /// import time so search stays cheap.
  static const _createKnowledgeSectionsTable = '''
    CREATE TABLE knowledge_sections (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      doc_id INTEGER NOT NULL,
      position INTEGER NOT NULL,
      title TEXT NOT NULL,
      body TEXT NOT NULL
    )
  ''';

  static const _createKnowledgeSectionsDocIndex =
      'CREATE INDEX idx_knowledge_sections_doc ON knowledge_sections(doc_id)';

  Future<String> _resolvePath() async {
    final override = _overridePath;
    if (override != null) return override;
    if (Platform.isAndroid || Platform.isIOS) {
      final dir = await getApplicationDocumentsDirectory();
      return p.join(dir.path, 'triiq.db');
    }
    // Desktop: the per-user app-data folder (on Windows
    // %APPDATA%\<company>\triiq). Not the working directory: that depends
    // on how the app was started — a shortcut or the installer can make it
    // the read-only install folder, or a different folder each time, so the
    // cache would fail to open or seem to vanish.
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    final path = p.join(dir.path, 'triiq.db');
    await migrateLegacyDatabase(
      from: p.join(Directory.current.path, 'triiq.db'),
      to: path,
    );
    return path;
  }

  /// Moves a database left in the working directory by earlier versions to
  /// [to], once — only when nothing is at [to] yet, so an existing database
  /// is never overwritten. SQLite's `-wal`/`-shm` side files move with it.
  /// A failure leaves the old file where it was and starts fresh.
  @visibleForTesting
  static Future<void> migrateLegacyDatabase({
    required String from,
    required String to,
  }) async {
    try {
      if (from == to) return;
      final legacy = File(from);
      if (!await legacy.exists() || await File(to).exists()) return;
      for (final suffix in const ['', '-wal', '-shm']) {
        final f = File('$from$suffix');
        if (await f.exists()) await f.copy('$to$suffix');
      }
      for (final suffix in const ['', '-wal', '-shm']) {
        final f = File('$from$suffix');
        if (await f.exists()) await f.delete();
      }
    } catch (error) {
      debugPrint('AppDatabase: cannot move the old database: $error');
    }
  }
}
