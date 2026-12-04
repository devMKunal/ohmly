/// Route paths. Use these instead of string literals.
abstract final class Routes {
  static const home = '/';
  static const room = '/room/:roomId';

  static String roomFor(String roomId) => '/room/$roomId';
}
