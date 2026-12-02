import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';

/// Why a sync could not finish, in terms the athlete can act on.
enum SyncFailureKind {
  /// The connection or the server took too long, even after retries.
  timeout,

  /// No network (offline, DNS, refused connection).
  offline,

  /// Intervals.icu throttled us (429) and kept doing so after retries.
  rateLimited,

  /// Intervals.icu answered 5xx after retries.
  server,

  /// The key or token was rejected (401/403): connect again.
  unauthorized,

  /// Not connected to Intervals.icu at all.
  notConnected,

  /// Anything else.
  unknown,
}

/// A typed, localizable sync error replacing a bare `DioException`.
class SyncException implements Exception {
  const SyncException(this.kind, {this.cause, this.statusCode});

  final SyncFailureKind kind;
  final Object? cause;
  final int? statusCode;

  /// Maps any thrown [error] to a [SyncException] (idempotent).
  factory SyncException.from(Object error) {
    if (error is SyncException) return error;
    if (error is DioException) {
      final status = error.response?.statusCode;
      final kind = switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => SyncFailureKind.timeout,
        DioExceptionType.connectionError => SyncFailureKind.offline,
        _ when status == 401 || status == 403 => SyncFailureKind.unauthorized,
        _ when status == 429 => SyncFailureKind.rateLimited,
        _ when status != null && status >= 500 => SyncFailureKind.server,
        _ => SyncFailureKind.unknown,
      };
      return SyncException(kind, cause: error, statusCode: status);
    }
    if (error is StateError) {
      return SyncException(SyncFailureKind.notConnected, cause: error);
    }
    return SyncException(SyncFailureKind.unknown, cause: error);
  }

  String message(AppLocalizations l10n) => switch (kind) {
    SyncFailureKind.timeout => l10n.syncErrorTimeout,
    SyncFailureKind.offline => l10n.syncErrorOffline,
    SyncFailureKind.rateLimited => l10n.syncErrorRateLimited,
    SyncFailureKind.server => l10n.syncErrorServer,
    SyncFailureKind.unauthorized => l10n.syncErrorUnauthorized,
    SyncFailureKind.notConnected => l10n.syncErrorNotConnected,
    SyncFailureKind.unknown => l10n.syncErrorUnknown('$cause'),
  };

  @override
  String toString() =>
      'SyncException(${kind.name}'
      '${statusCode == null ? '' : ', HTTP $statusCode'}): $cause';
}

/// The athlete-facing text for any error a sync threw.
String describeSyncError(AppLocalizations l10n, Object error) =>
    SyncException.from(error).message(l10n);

/// Retry with exponential backoff and jitter for transient failures:
/// timeouts, connection errors, 5xx and 429 (honouring `Retry-After`).
class RetryPolicy {
  const RetryPolicy({
    this.maxAttempts = 4,
    this.baseDelay = const Duration(seconds: 1),
    this.maxDelay = const Duration(seconds: 30),
  });

  /// No retries, no waiting — for tests that assert a single attempt.
  const RetryPolicy.none()
    : maxAttempts = 1,
      baseDelay = Duration.zero,
      maxDelay = Duration.zero;

  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;

  /// Whether [error] is worth another attempt.
  static bool isTransient(Object error) {
    if (error is! DioException) return false;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      default:
        final status = error.response?.statusCode;
        return status == 429 || (status != null && status >= 500);
    }
  }

  /// The `Retry-After` header in seconds, if present and numeric.
  static Duration? retryAfter(DioException error) {
    final value = error.response?.headers.value('retry-after');
    final seconds = value == null ? null : int.tryParse(value.trim());
    return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
  }

  /// How long to wait before attempt [attempt] (1-based, the one that just
  /// failed) is retried.
  Duration delayFor(int attempt, Object error, Random random) {
    final serverAsked = error is DioException ? retryAfter(error) : null;
    if (serverAsked != null) {
      return serverAsked > maxDelay ? maxDelay : serverAsked;
    }
    final exponential = baseDelay * pow(2, attempt - 1).toInt();
    final capped = exponential > maxDelay ? maxDelay : exponential;
    // Full jitter on the upper half: 50–100 % of the computed delay.
    final factor = 0.5 + random.nextDouble() / 2;
    return Duration(microseconds: (capped.inMicroseconds * factor).round());
  }
}

/// Keeps requests under Intervals.icu's 10 calls/s per IP by spacing them.
class SyncRateLimiter {
  SyncRateLimiter({
    this.minGap = const Duration(milliseconds: 125),
    DateTime Function()? now,
    Future<void> Function(Duration)? sleep,
  }) : _now = now ?? DateTime.now,
       _sleep = sleep ?? ((d) => Future<void>.delayed(d));

  /// 125 ms between request starts = at most 8 per second.
  final Duration minGap;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _sleep;

  DateTime? _nextSlot;
  Future<void> _tail = Future<void>.value();

  /// Completes when the caller may send a request. Callers are served in
  /// order, each at least [minGap] after the previous one.
  Future<void> acquire() {
    final turn = _tail.then((_) async {
      final slot = _nextSlot;
      final now = _now();
      if (slot != null && slot.isAfter(now)) {
        await _sleep(slot.difference(now));
      }
      _nextSlot = _now().add(minGap);
    });
    _tail = turn.then((_) {}, onError: (_) {});
    return turn;
  }
}

/// Runs [request] under [limiter] and [policy]: each attempt first waits for
/// the limiter, transient failures wait and retry.
Future<T> sendWithRetry<T>(
  Future<T> Function() request, {
  required SyncRateLimiter limiter,
  RetryPolicy policy = const RetryPolicy(),
  Random? random,
  Future<void> Function(Duration)? sleep,
}) async {
  final rng = random ?? Random();
  final wait = sleep ?? ((Duration d) => Future<void>.delayed(d));
  for (var attempt = 1; ; attempt++) {
    await limiter.acquire();
    try {
      return await request();
    } catch (error) {
      if (attempt >= policy.maxAttempts || !RetryPolicy.isTransient(error)) {
        rethrow;
      }
      final delay = policy.delayFor(attempt, error, rng);
      debugPrint(
        'Sync: attempt $attempt failed ($error); retrying in '
        '${delay.inMilliseconds} ms',
      );
      await wait(delay);
    }
  }
}

/// How far a long sync has come, for "Synced 2023 of 2018–2026".
@immutable
class SyncProgress {
  const SyncProgress({
    required this.chunkOldest,
    required this.chunkNewest,
    required this.done,
    required this.total,
    required this.rangeOldest,
    required this.rangeNewest,
  });

  /// The window just finished (or being fetched).
  final DateTime chunkOldest;
  final DateTime chunkNewest;

  /// Chunks completed and chunks in the whole range.
  final int done;
  final int total;

  /// The whole range being synced.
  final DateTime rangeOldest;
  final DateTime rangeNewest;

  /// The year being worked on (the newest one in the current window).
  int get year => chunkNewest.year;
}

/// Splits [oldest]..[newest] into windows of at most [days] days, newest
/// first, so the most relevant data lands first and an interrupted sync
/// leaves a contiguous recent range.
List<(DateTime, DateTime)> chunkRange(
  DateTime oldest,
  DateTime newest, {
  int days = 90,
}) {
  final start = DateTime(oldest.year, oldest.month, oldest.day);
  var end = DateTime(newest.year, newest.month, newest.day);
  final chunks = <(DateTime, DateTime)>[];
  while (!end.isBefore(start)) {
    // Calendar arithmetic, not Duration: stays correct across DST changes.
    var from = DateTime(end.year, end.month, end.day - (days - 1));
    if (from.isBefore(start)) from = start;
    chunks.add((from, end));
    end = DateTime(from.year, from.month, from.day - 1);
  }
  return chunks;
}
