import 'package:material_ui/material_ui.dart';

import 'core/config/flavor.dart';
import 'core/di/injector.dart';
import 'core/error/error_reporter.dart';
import 'core/error/global_error_handlers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Shared start-up for every flavor: wire dependencies, then run the app.
void bootstrap(Flavor flavor) {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies(flavor);
  installGlobalErrorHandlers(getIt<ErrorReporter>());
  runApp(OhmlyApp(flavor: flavor));
}

class OhmlyApp extends StatelessWidget {
  const OhmlyApp({super.key, required this.flavor});

  final Flavor flavor;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: flavor.appName,
      debugShowCheckedModeBanner: flavor == Flavor.dev,
      theme: AppTheme.dusk,
      routerConfig: appRouter,
    );
  }
}
