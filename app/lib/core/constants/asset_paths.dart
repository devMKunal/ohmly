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
  static String scene(String id) => '$scenes/$id.vec';
  static String sceneData(String id) => '$scenes/$id.scene.json';
}
