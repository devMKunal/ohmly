/// Route paths. Use these instead of string literals.
abstract final class Routes {
  /// The town map.
  static const home = '/';

  /// A chapter's street, under the town so Back returns to it.
  static const street = 'street/:chapter';
  static const chapterParam = 'chapter';

  /// Query parameter naming a level whose bulbs fly into its home.
  static const arriveParam = 'arrive';

  /// Every level as a plain list (the town's side door).
  static const levels = 'levels';
  static const levelsPath = '/levels';

  static const room = '/room/:roomId';

  /// The debug level editor (dev builds only).
  static const editor = '/editor';

  static String roomFor(String roomId) => '/room/$roomId';

  static String streetFor(int chapter, {String? arriving}) => Uri(
    path: '/street/$chapter',
    queryParameters: arriving == null ? null : {arriveParam: arriving},
  ).toString();
}
