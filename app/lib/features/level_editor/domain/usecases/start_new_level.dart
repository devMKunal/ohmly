import 'package:ohmly_domain/ohmly_domain.dart';

/// An empty level to build up, on [scene] or on a plain grid. Par 0 and
/// switch on neutral fails, as on every chapter that teaches it; the
/// author changes both in the Level panel.
class StartNewLevel {
  const StartNewLevel();

  static const newId = 'new_level';
  static const newTitle = 'New level';

  Level call(SceneRef? scene) => Level(
    id: newId,
    title: newTitle,
    fittings: const [],
    given: Wiring.empty,
    safety: SafetyRule.fail,
    lanes: LaneMap(nodes: const {}, edges: const [], ports: const {}),
    scene: scene,
  );
}
