import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:triiq/data/db/app_database.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/data/repositories/activities_repository.dart';

void main() {
  test('getPage walks 1 200 activities newest first without gaps', () async {
    final dir = await Directory.systemTemp.createTemp('triiq_paging');
    final database = AppDatabase.atPath(p.join(dir.path, 'triiq.db'));
    addTearDown(() async {
      await database.quiesce();
      await dir.delete(recursive: true);
    });
    final repo = ActivitiesRepository(database: database);
    final start = DateTime(2024);
    await repo.upsertAll([
      for (var i = 0; i < 1200; i++)
        LocalActivity(
          id: 'a$i',
          date: start.add(Duration(days: i)).toIso8601String().substring(0, 10),
          type: 'Run',
          name: 'r$i',
          movingTime: 60,
          distance: 100,
          trainingLoad: 1,
          raw: const {},
          syncedAt: DateTime(2026),
        ),
    ]);
    final ids = <String>[];
    var offset = 0;
    while (true) {
      final page = await repo.getPage(limit: 500, offset: offset);
      if (page.isEmpty) break;
      ids.addAll(page.map((a) => a.id));
      offset += page.length;
    }
    expect(ids, hasLength(1200));
    expect(ids.toSet(), hasLength(1200));
    expect(ids.first, 'a1199');
    expect(ids.last, 'a0');
  });
}
