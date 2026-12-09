import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:triiq/data/db/app_database.dart';

void main() {
  late Directory dir;
  late AppDatabase db;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    dir = await Directory.systemTemp.createTemp('triiq_quiesce');
    db = AppDatabase.atPath(p.join(dir.path, 'triiq.db'));
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('quiesce on an unused database returns at once', () async {
    final watch = Stopwatch()..start();
    await db.quiesce();
    expect(watch.elapsedMilliseconds, lessThan(50));
  });

  test('quiesce lets reads that are still running finish', () async {
    // Reads started but not awaited, like a widget's background load.
    final reads = <Future<Object?>>[
      for (var i = 0; i < 5; i++)
        db.database.then((d) => d.rawQuery('SELECT * FROM activities')),
    ];
    await db.quiesce();
    await db.close();
    // Every read completed before the close: none failed with "closed".
    for (final r in reads) {
      await r;
    }
  });
}
