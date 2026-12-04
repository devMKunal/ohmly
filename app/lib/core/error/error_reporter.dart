import 'package:flutter/foundation.dart';

/// Where unexpected errors go. Injected, never global: debug builds use
/// [DebugErrorReporter], prod switches to a Crashlytics reporter in week 7.
abstract interface class ErrorReporter {
  void report(Object error, StackTrace? stack, {bool fatal = false});
}

class DebugErrorReporter implements ErrorReporter {
  const DebugErrorReporter();

  @override
  void report(Object error, StackTrace? stack, {bool fatal = false}) {
    debugPrint('[${fatal ? 'FATAL' : 'error'}] $error');
    if (stack != null) debugPrintStack(stackTrace: stack, maxFrames: 12);
  }
}
