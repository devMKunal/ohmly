/// Every asset path in one place, so a renamed file breaks at one line.
abstract final class AssetPaths {
  static const levels = 'assets/levels';
  static const scenes = 'assets/scenes';
  static const fittings = 'assets/fittings';
  static const learning = 'assets/learning';
  static const audio = 'assets/audio';

  /// The level files in play order.
  static const levelIndex = '$levels/index.json';
  static String level(String id) => '$levels/$id.json';

  static String chapter(int n) =>
      '$levels/ch${n.toString().padLeft(2, '0')}.json';

  /// Scene art, compiled from SVG at build time (load with
  /// `AssetBytesLoader`).
  static String scene(String art) => '$scenes/$art.svg';

  static const fittingDb = '$fittings/db.svg';
  static const fittingSwitch = '$fittings/switch.svg';
  static const fittingRose = '$fittings/rose.svg';
}
