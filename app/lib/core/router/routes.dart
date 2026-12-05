/// Route paths. Use these instead of string literals.
abstract final class Routes {
  static const home = '/';
  static const room = '/room/:roomId';

  /// The debug level editor (dev builds only).
  static const editor = '/editor';

  static String roomFor(String roomId) => '/room/$roomId';
}
