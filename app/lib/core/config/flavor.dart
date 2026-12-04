import 'package:flutter/services.dart' show appFlavor;

/// Build flavor, picked by `--flavor` on the build command. Dev has test ad
/// units, a separate Firebase project and the debug level editor; prod is
/// what ships on Play.
enum Flavor {
  dev(appName: 'Ohmly Dev'),
  prod(appName: 'Ohmly');

  const Flavor({required this.appName});

  final String appName;

  /// The flavor this build was made with. `appFlavor` is a compile-time
  /// constant, so `if (Flavor.isDev)` code (like the level editor) is
  /// dropped from prod builds. No flavor (for example `flutter test`) = dev.
  static Flavor get current => isProd ? prod : dev;

  static const bool isProd = appFlavor == 'prod';
  static const bool isDev = !isProd;
}
