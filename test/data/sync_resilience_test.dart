import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triiq/client/intervalls/intervalls_client.dart';
import 'package:triiq/data/db/app_database.dart';
import 'package:triiq/data/intervals_session.dart';
import 'package:triiq/data/repositories/activities_repository.dart';
import 'package:triiq/data/repositories/events_repository.dart';
import 'package:triiq/data/repositories/sync_state_repository.dart';
import 'package:triiq/data/repositories/wellness_repository.dart';
import 'package:triiq/data/sync/sync_service.dart';
import 'package:triiq/data/sync/sync_support.dart';
import 'package:triiq/util/clock.dart';

/// Answers every request with an empty JSON list, or fails per [script].
class _Adapter implements HttpClientAdapter {
  _Adapter({this.script});

  /// Returns an error to throw for request number [n] (1-based), or null.
  final DioException? Function(int n, RequestOptions o)? script;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final error = script?.call(requests.length, options);
    if (error != null) throw error;
    return ResponseBody.fromString(
      '[]',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

DioException _status(RequestOptions o, int code, {String? retryAfter}) =>
    DioException(
      requestOptions: o,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: o,
        statusCode: code,
        headers: Headers.fromMap({
          if (retryAfter != null) 'retry-after': [retryAfter],
        }),
      ),
    );

DioException _timeout(RequestOptions o) =>
    DioException(requestOptions: o, type: DioExceptionType.receiveTimeout);

void main() {
  group('sendWithRetry', () {
    final ro = RequestOptions(path: '/x');
    late List<Duration> waits;
    late SyncRateLimiter limiter;

    setUp(() {
      waits = [];
      limiter = SyncRateLimiter(minGap: Duration.zero);
    });

    Future<int> run(DioException? Function(int attempt) failure) {
      var attempt = 0;
      return sendWithRetry<int>(
        () async {
          attempt++;
          final e = failure(attempt);
          if (e != null) throw e;
          return attempt;
        },
        limiter: limiter,
        random: Random(1),
        sleep: (d) async => waits.add(d),
      );
    }

    test('429 waits for Retry-After, then succeeds', () async {
      final result = await run(
        (n) => n == 1 ? _status(ro, 429, retryAfter: '7') : null,
      );
      expect(result, 2);
      expect(waits, [const Duration(seconds: 7)]);
    });

    test('timeouts back off exponentially with jitter', () async {
      final result = await run((n) => n < 4 ? _timeout(ro) : null);
      expect(result, 4);
      expect(waits, hasLength(3));
      // 1 s, 2 s, 4 s, each between 50 % and 100 %.
      for (var i = 0; i < 3; i++) {
        final full = Duration(seconds: 1 << i);
        expect(waits[i], lessThanOrEqualTo(full));
        expect(waits[i], greaterThanOrEqualTo(full * 0.5));
      }
    });

    test('5xx is retried, then the last error surfaces', () async {
      await expectLater(
        run((_) => _status(ro, 503)),
        throwsA(isA<DioException>()),
      );
      expect(waits, hasLength(3)); // 4 attempts, 3 waits
    });

    test('4xx other than 429 is not retried', () async {
      await expectLater(
        run((_) => _status(ro, 404)),
        throwsA(isA<DioException>()),
      );
      expect(waits, isEmpty);
    });
  });

  group('SyncRateLimiter', () {
    test('never lets more than 10 requests start in any second', () async {
      var now = DateTime(2026, 1, 1);
      final limiter = SyncRateLimiter(
        now: () => now,
        sleep: (d) async => now = now.add(d),
      );
      final starts = <DateTime>[];
      for (var i = 0; i < 60; i++) {
        await limiter.acquire();
        starts.add(now);
      }
      for (var i = 0; i + 10 < starts.length; i++) {
        expect(
          starts[i + 10].difference(starts[i]),
          greaterThan(const Duration(seconds: 1)),
          reason: 'requests $i..${i + 10} started within one second',
        );
      }
    });
  });

  group('SyncException.from', () {
    final ro = RequestOptions(path: '/x');
    test('maps Dio failures to kinds', () {
      expect(SyncException.from(_timeout(ro)).kind, SyncFailureKind.timeout);
      expect(
        SyncException.from(_status(ro, 429)).kind,
        SyncFailureKind.rateLimited,
      );
      expect(SyncException.from(_status(ro, 502)).kind, SyncFailureKind.server);
      expect(
        SyncException.from(_status(ro, 401)).kind,
        SyncFailureKind.unauthorized,
      );
      expect(
        SyncException.from(
          DioException(
            requestOptions: ro,
            type: DioExceptionType.connectionError,
          ),
        ).kind,
        SyncFailureKind.offline,
      );
      expect(
        SyncException.from(StateError('x')).kind,
        SyncFailureKind.notConnected,
      );
    });
  });

  group('chunkRange', () {
    test('windows run newest to oldest and cover the range exactly', () {
      final chunks = chunkRange(DateTime(2024, 1, 1), DateTime(2024, 12, 31));
      expect(chunks.first.$2, DateTime(2024, 12, 31));
      expect(chunks.last.$1, DateTime(2024, 1, 1));
      for (var i = 0; i + 1 < chunks.length; i++) {
        expect(
          chunks[i + 1].$2,
          DateTime(chunks[i].$1.year, chunks[i].$1.month, chunks[i].$1.day - 1),
        );
      }
      for (final (from, to) in chunks) {
        expect(to.difference(from).inDays, lessThan(90));
      }
    });

    test('a short range is a single window', () {
      expect(
        chunkRange(DateTime(2026, 3, 1), DateTime(2026, 3, 31)),
        hasLength(1),
      );
    });
  });

  group('SyncService long syncs', () {
    late Directory dir;
    late AppDatabase database;
    late _Adapter adapter;
    late SyncService Function() service;

    setUp(() async {
      debugSetClock(() => DateTime(2026, 6, 15, 9));
      SharedPreferences.setMockInitialValues({});
      dir = await Directory.systemTemp.createTemp('triiq_sync_resilience');
      database = AppDatabase.atPath(p.join(dir.path, 'triiq.db'));
      adapter = _Adapter();
      SyncService build() {
        final client = IntervallsClient(
          dio: Dio(BaseOptions(baseUrl: IntervallsClient.basePath))
            ..httpClientAdapter = adapter,
        );
        return SyncService(
          session: IntervalsSession.forTesting(client: client, athleteId: 'i1'),
          wellnessRepository: WellnessRepository(database: database),
          activitiesRepository: ActivitiesRepository(database: database),
          eventsRepository: EventsRepository(database: database),
          syncStateRepository: SyncStateRepository(database: database),
          copyEvents: () async => true,
          limiter: SyncRateLimiter(minGap: Duration.zero),
          sleep: (_) async {},
        );
      }

      service = build;
    });

    tearDown(() async {
      debugSetClock(null);
      await database.close();
      await dir.delete(recursive: true);
    });

    test('a year is fetched in 90-day windows, three requests each', () async {
      await service().syncRange(DateTime(2025, 6, 16), DateTime(2026, 6, 15));
      // 365 days / 90 = 5 windows × (wellness, activities, events).
      expect(adapter.requests, hasLength(15));
    });

    test(
      'an interrupted sync resumes from the last completed window',
      () async {
        final oldest = DateTime(2025, 6, 16);
        final newest = DateTime(2026, 6, 15);
        // Fail the 8th request (window 3's wellness) with a 400: not retried.
        var failing = true;
        final flaky = _Adapter(
          script: (n, o) => failing && n == 8 ? _status(o, 400) : null,
        );
        adapter = flaky;
        await expectLater(
          service().syncRange(oldest, newest),
          throwsA(isA<SyncException>()),
        );
        expect(flaky.requests, hasLength(8)); // two windows done

        failing = false;
        flaky.requests.clear();
        await service().syncRange(oldest, newest);
        // Windows 3, 4, 5 remain: 9 requests, not 15.
        expect(flaky.requests, hasLength(9));
      },
    );

    test('a failure is reported as a typed SyncException', () async {
      adapter = _Adapter(script: (n, o) => _status(o, 401));
      await expectLater(
        service().syncRange(DateTime(2026, 6, 1), DateTime(2026, 6, 15)),
        throwsA(
          isA<SyncException>().having(
            (e) => e.kind,
            'kind',
            SyncFailureKind.unauthorized,
          ),
        ),
      );
    });

    test('requests never exceed 10 per second in a real run', () async {
      var now = DateTime(2026, 1, 1);
      final starts = <DateTime>[];
      adapter = _Adapter(
        script: (n, o) {
          starts.add(now);
          return null;
        },
      );
      final svc = SyncService(
        session: IntervalsSession.forTesting(
          client: IntervallsClient(
            dio: Dio(BaseOptions(baseUrl: IntervallsClient.basePath))
              ..httpClientAdapter = adapter,
          ),
          athleteId: 'i1',
        ),
        wellnessRepository: WellnessRepository(database: database),
        activitiesRepository: ActivitiesRepository(database: database),
        eventsRepository: EventsRepository(database: database),
        syncStateRepository: SyncStateRepository(database: database),
        copyEvents: () async => true,
        limiter: SyncRateLimiter(
          now: () => now,
          sleep: (d) async => now = now.add(d),
        ),
      );
      await svc.syncRange(DateTime(2024, 1, 1), DateTime(2026, 6, 15));
      expect(starts.length, greaterThan(20));
      for (var i = 0; i + 10 < starts.length; i++) {
        expect(
          starts[i + 10].difference(starts[i]),
          greaterThan(const Duration(seconds: 1)),
        );
      }
    });
  });
}
