import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../util/clock.dart';
import 'redactor.dart';

/// A local-first, size-capped error log. Nothing here leaves the device
/// unless the athlete exports it from Settings → Share diagnostics.
///
/// Every line goes through [Redactor] before it is written. Two files rotate:
/// `triiq-diagnostics.log` and, once that reaches [maxBytes], the previous
/// one as `triiq-diagnostics.1.log` — so the log never exceeds twice the cap.
class ErrorLog {
  ErrorLog({Directory? directory, this.maxBytes = 256 * 1024})
    : _directory = directory;

  static final ErrorLog instance = ErrorLog();

  /// Size at which the current file rotates.
  final int maxBytes;

  Directory? _directory;
  Future<void> _tail = Future<void>.value();

  /// In-memory copy used where there is no file system (web) and as a
  /// fallback when the file cannot be written.
  final List<String> _memory = [];
  static const _memoryLines = 500;

  static const fileName = 'triiq-diagnostics.log';
  static const rotatedName = 'triiq-diagnostics.1.log';

  Future<Directory?> _dir() async {
    if (_directory != null) return _directory;
    if (kIsWeb) return null;
    try {
      final base = await getApplicationSupportDirectory();
      final dir = Directory(p.join(base.path, 'diagnostics'));
      await dir.create(recursive: true);
      return _directory = dir;
    } catch (_) {
      // expected: the log must never throw
      return null;
    }
  }

  /// Records [error] from [source] (a short tag such as `sync` or
  /// `background`). Fire-and-forget and never throws, so it is safe inside a
  /// `catch` block or an error handler.
  void record(
    String source,
    Object error, [
    StackTrace? stack,
    String level = 'ERROR',
  ]) {
    try {
      final buffer = StringBuffer()
        ..write(clockNow().toIso8601String())
        ..write(' $level [$source] ')
        ..write(error);
      if (stack != null) {
        // The top frames are enough to locate a crash; the rest is noise.
        final frames = stack.toString().split('\n').take(12).join('\n');
        buffer
          ..write('\n')
          ..write(frames);
      }
      final line = Redactor.redact(buffer.toString());
      debugPrint(line);
      _tail = _tail.then((_) => _append(line)).catchError((Object _) {});
    } catch (_) {
      // expected: logging must never be the thing that fails.
    }
  }

  Future<void> _append(String line) async {
    _memory.add(line);
    if (_memory.length > _memoryLines) _memory.removeAt(0);
    final dir = await _dir();
    if (dir == null) return;
    final file = File(p.join(dir.path, fileName));
    if (await file.exists() && await file.length() >= maxBytes) {
      final old = File(p.join(dir.path, rotatedName));
      if (await old.exists()) await old.delete();
      await file.rename(old.path);
    }
    await file.writeAsString('$line\n', mode: FileMode.append, flush: true);
  }

  /// Completes once every line recorded so far has been written.
  Future<void> flush() => _tail;

  /// The whole log, oldest first.
  Future<String> read() async {
    await flush();
    final dir = await _dir();
    if (dir == null) return _memory.join('\n');
    final parts = <String>[];
    for (final name in [rotatedName, fileName]) {
      final file = File(p.join(dir.path, name));
      if (await file.exists()) parts.add(await file.readAsString());
    }
    return parts.join();
  }

  Future<void> clear() async {
    await flush();
    _memory.clear();
    final dir = await _dir();
    if (dir == null) return;
    for (final name in [rotatedName, fileName]) {
      final file = File(p.join(dir.path, name));
      if (await file.exists()) await file.delete();
    }
  }
}

/// Logs a caught error that is otherwise handled by carrying on.
void logCaught(String source, Object error, [StackTrace? stack]) =>
    ErrorLog.instance.record(source, error, stack, 'CAUGHT');
