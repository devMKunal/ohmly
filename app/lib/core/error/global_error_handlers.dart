import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'error_reporter.dart';

/// Catches everything nobody else did: framework errors, uncaught async
/// errors and errors thrown inside any bloc. Call once from bootstrap.
void installGlobalErrorHandlers(ErrorReporter reporter) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    reporter.report(details.exception, details.stack, fatal: true);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.report(error, stack, fatal: true);
    return true;
  };

  Bloc.observer = AppBlocObserver(reporter);
}

/// Reports any error a bloc throws, so blocs themselves need no try/catch.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._reporter);

  final ErrorReporter _reporter;

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _reporter.report(error, stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
