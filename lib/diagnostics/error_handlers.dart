import 'dart:async';

import 'package:flutter/foundation.dart';

import 'error_log.dart';

/// Runs [body] with every uncaught error written to [log] (default: the
/// app-wide [ErrorLog]): Flutter framework errors, uncaught platform/async
/// errors and errors that escape the zone.
///
/// The previous Flutter handler still runs, so the red screen and console
/// output in debug builds are unchanged.
void runWithErrorCapture(void Function() body, {ErrorLog? log}) {
  final sink = log ?? ErrorLog.instance;
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    sink.record('flutter', details.exception, details.stack, 'FATAL');
    (previous ?? FlutterError.presentError)(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    sink.record('platform', error, stack, 'FATAL');
    return true;
  };
  runZonedGuarded(
    body,
    (error, stack) => sink.record('zone', error, stack, 'FATAL'),
  );
}
