import 'package:ohmly_domain/ohmly_domain.dart';

/// The painted rooms a new level can be built on.
abstract interface class SceneCatalogDataSource {
  List<SceneRef> scenes();
}

/// The scene art in `assets/scenes`, with its size in metres (the SVG
/// view box is 100 units per metre). Add a row when new art lands.
class BundledSceneCatalog implements SceneCatalogDataSource {
  const BundledSceneCatalog();

  static const _scenes = [
    SceneRef(art: 'stairwell_a2', width: 3.58, height: 4.7),
    SceneRef(art: 'corridor_school', width: 6.6, height: 3.4),
    SceneRef(art: 'godown_tunnel', width: 6.8, height: 3.8),
  ];

  @override
  List<SceneRef> scenes() => _scenes;
}
