import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:triiq/diagnostics/diagnostics_report.dart';
import 'package:triiq/diagnostics/error_handlers.dart';
import 'package:triiq/diagnostics/error_log.dart';
import 'package:triiq/diagnostics/redactor.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/settings/diagnostics_section.dart';
import 'package:triiq/util/clock.dart';

void main() {
  group('Redactor', () {
    test('removes API keys and OAuth tokens', () {
      const secret = 'a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6';
      for (final text in [
        'Authorization: Bearer $secret',
        'GET failed, headers {Authorization: Basic QVBJX0tFWTpzZWNyZXQ=}',
        'api_key=$secret',
        '{"access_token": "$secret"}',
        'refresh_token: $secret',
        'key sk-ant-api03-abcdefghijklmnop failed',
        'opaque $secret end',
      ]) {
        final out = Redactor.redact(text);
        expect(out, isNot(contains(secret)), reason: text);
        expect(out, isNot(contains('QVBJX0tFWTpzZWNyZXQ=')), reason: text);
        expect(out, isNot(contains('sk-ant')), reason: text);
        expect(out, contains(Redactor.mark), reason: text);
      }
    });

    test('removes LLM prompt text', () {
      const prompt = 'How tired should I be after my 3 hour long ride?';
      final out = Redactor.redact(
        '{"model":"x","messages":[{"role":"user","content":"$prompt"}],'
        '"prompt":"$prompt"}',
      );
      expect(out, isNot(contains('tired')));
      expect(out, isNot(contains('3 hour')));
    });

    test('removes health values and identifiers', () {
      final out = Redactor.redact(
        'wellness {ctl: 64.2, "hrv": 81, restingHR=47} for i123456 '
        'user max@example.com',
      );
      expect(out, isNot(contains('64.2')));
      expect(out, isNot(contains('81')));
      expect(out, isNot(contains('47')));
      expect(out, isNot(contains('i123456')));
      expect(out, isNot(contains('example.com')));
    });

    test('leaves ordinary error text readable', () {
      const text = 'DioException [receive timeout]: GET /api/v1/athlete';
      expect(Redactor.redact(text), contains('receive timeout'));
    });
  });

  group('ErrorLog', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('triiq_errorlog');
      debugSetClock(() => DateTime(2026, 5, 1, 12));
    });
    tearDown(() async {
      debugSetClock(null);
      await dir.delete(recursive: true);
    });

    test('writes redacted lines to a local file', () async {
      final log = ErrorLog(directory: dir);
      log.record('sync', 'boom token=abcdef0123456789abcdef0123456789');
      await log.flush();
      final text = File(p.join(dir.path, ErrorLog.fileName)).readAsStringSync();
      expect(text, contains('[sync] boom'));
      expect(text, isNot(contains('abcdef0123456789')));
      expect(await log.read(), text);
    });

    test('rotates at the size cap and never grows unbounded', () async {
      final log = ErrorLog(directory: dir, maxBytes: 400);
      for (var i = 0; i < 100; i++) {
        log.record('t', 'line number $i with some padding text');
      }
      await log.flush();
      final current = File(p.join(dir.path, ErrorLog.fileName));
      final rotated = File(p.join(dir.path, ErrorLog.rotatedName));
      expect(rotated.existsSync(), isTrue);
      expect(current.lengthSync(), lessThan(400 + 200));
      final all = await log.read();
      expect(all, contains('line number 99'));
      expect(all, isNot(contains('line number 0 ')));
    });

    test('clear removes everything', () async {
      final log = ErrorLog(directory: dir)..record('t', 'x');
      await log.clear();
      expect(await log.read(), isEmpty);
    });
  });

  test('uncaught Flutter and async errors reach the log', () async {
    final dir = await Directory.systemTemp.createTemp('triiq_handlers');
    addTearDown(() => dir.delete(recursive: true));
    final log = ErrorLog(directory: dir);
    final savedFlutter = FlutterError.onError;
    final savedPlatform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = savedFlutter;
      PlatformDispatcher.instance.onError = savedPlatform;
    });

    var presented = false;
    FlutterError.onError = (_) => presented = true;
    runWithErrorCapture(() {
      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('framework failure')),
      );
      Future<void>.error(StateError('async failure'));
    }, log: log);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final text = await log.read();
    expect(text, contains('framework failure'));
    expect(text, contains('async failure'));
    expect(presented, isTrue, reason: 'the previous handler still runs');
  });

  test('the report carries version, platform, schema and log', () async {
    final dir = await Directory.systemTemp.createTemp('triiq_report');
    addTearDown(() => dir.delete(recursive: true));
    final log = ErrorLog(directory: dir)..record('sync', 'it broke');
    final text = await DiagnosticsReport(
      log: log,
      appInfo: () async => null,
    ).build();
    expect(text, contains('Platform:'));
    expect(text, contains('Schema version: 8'));
    expect(text, contains('Last sync state:'));
    expect(text, contains('it broke'));
  });

  for (final locale in const [Locale('en'), Locale('de')]) {
    testWidgets('Share diagnostics is localized (${locale.languageCode})', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: DiagnosticsSettingsSection()),
        ),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(DiagnosticsSettingsSection)),
      )!;
      expect(find.text(l10n.diagShare), findsOneWidget);
      expect(
        l10n.diagShare,
        locale.languageCode == 'de' ? 'Diagnose teilen' : 'Share diagnostics',
      );
    });
  }
}
