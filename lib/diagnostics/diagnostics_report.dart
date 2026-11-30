import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/db/app_database.dart';
import '../data/repositories/sync_state_repository.dart';
import '../info/app_info.dart';
import '../util/clock.dart';
import 'error_log.dart';

/// The text a "Share diagnostics" export contains: app version, platform,
/// schema version, the last sync state and the (already redacted) error log.
/// No credentials, prompts or health values — see `Redactor`.
class DiagnosticsReport {
  DiagnosticsReport({
    ErrorLog? log,
    SyncStateRepository? syncState,
    Future<AppInfo?> Function()? appInfo,
  }) : _log = log ?? ErrorLog.instance,
       _syncState = syncState,
       _appInfo = appInfo ?? AppInfo.load;

  final ErrorLog _log;
  final SyncStateRepository? _syncState;
  final Future<AppInfo?> Function() _appInfo;

  Future<String> build() async {
    final info = await _appInfo();
    final out = StringBuffer()
      ..writeln('TriIQ diagnostics')
      ..writeln('Generated: ${clockNow().toIso8601String()}')
      ..writeln(
        'App: ${info == null ? 'unknown' : '${info.version}+${info.build}'}',
      )
      ..writeln('Platform: $platformName')
      ..writeln('Schema version: ${AppDatabase.schemaVersion}')
      ..writeln('Last sync state:');
    try {
      final repo = _syncState ?? SyncStateRepository();
      for (final scope in const ['activities', 'wellness', 'events']) {
        final state = await repo.get(scope);
        out.writeln(
          state == null
              ? '  $scope: never synced'
              : '  $scope: ${state.oldest}..${state.newest}, '
                    'last ${state.lastSyncedAt.toIso8601String()}',
        );
      }
    } catch (error, stack) {
      out.writeln('  unavailable');
      logCaught('diagnostics', error, stack);
    }
    out
      ..writeln()
      ..writeln('--- error log ---');
    final log = await _log.read();
    out.write(log.isEmpty ? '(empty)\n' : log);
    return out.toString();
  }
}

/// Moves the report to the athlete: share sheet on Android, "Save as" on
/// Windows. Nothing is sent anywhere by the app itself.
class DiagnosticsFiles {
  DiagnosticsFiles({DiagnosticsReport? report})
    : _report = report ?? DiagnosticsReport();

  final DiagnosticsReport _report;

  static bool get isMobile => Platform.isAndroid || Platform.isIOS;

  static String fileName(DateTime now) {
    String two(int v) => v.toString().padLeft(2, '0');
    return 'triiq-diagnostics-${now.year}${two(now.month)}${two(now.day)}-'
        '${two(now.hour)}${two(now.minute)}.txt';
  }

  /// Returns the saved path (desktop), or null when cancelled or shared.
  Future<String?> export() async {
    final text = await _report.build();
    final name = fileName(clockNow());
    if (isMobile) {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name');
      await file.writeAsString(text, flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'text/plain')]),
      );
      return null;
    }
    final location = await getSaveLocation(
      suggestedName: name,
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Text', extensions: ['txt']),
      ],
    );
    if (location == null) return null;
    await File(location.path).writeAsString(text, flush: true);
    return location.path;
  }
}
