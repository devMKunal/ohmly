import 'package:get_it/get_it.dart';

import '../../features/room/room_injection.dart';
import '../config/flavor.dart';
import '../error/error_reporter.dart';

final getIt = GetIt.instance;

/// Registers shared services, then each feature's own module. A new feature
/// adds one `registerXFeature(getIt)` line. Tests call [GetIt.reset] and
/// register fakes instead.
void configureDependencies(Flavor flavor) {
  getIt
    ..registerSingleton<Flavor>(flavor)
    ..registerSingleton<ErrorReporter>(const DebugErrorReporter());

  registerRoomFeature(getIt);
}
