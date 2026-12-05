import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:vector_graphics/vector_graphics.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_theme.dart';
import 'scene_bulb.dart';
import 'wire_paint.dart';

/// The painted room: the scene art (SVG), the laid wires, and each fitting
/// sitting on its lane node. Tapping a fitting opens its close-up. Lamps
/// glow when the circuit lights them; while every lamp is off the room
/// sits in the dusk wash from the design.
class RoomSceneView extends StatelessWidget {
  const RoomSceneView({
    super.key,
    required this.scene,
    required this.lanes,
    required this.fittings,
    required this.routes,
    this.roles = const {},
    required this.loads,
    required this.openFittingId,
    required this.onOpen,
  });

  final SceneRef scene;
  final LaneMap lanes;
  final List<Fitting> fittings;
  final List<RoutedWire> routes;

  /// Which wires are neutral; others are drawn as phase.
  final Map<Wire, WireRole> roles;
  final Map<String, LoadState> loads;
  final String? openFittingId;
  final ValueChanged<String> onOpen;

  bool _isLit(String id) => switch (loads[id]) {
    null || LoadState.off => false,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: scene.width / scene.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radius * 2),
        child: LayoutBuilder(
          builder: (context, box) {
            final perMetre = box.maxWidth / scene.width;
            final perUnit = perMetre / AppSizes.sceneUnitsPerMetre;
            Offset at(LanePoint p) =>
                Offset(p.x * perMetre, (scene.height - p.y) * perMetre);

            final lamps = [
              for (final f in fittings)
                if (f.kind.load != null && _isLit(f.id))
                  if (_node(f) case final p?)
                    at(p) + AppSizes.sceneGlowCentre * perUnit,
            ];

            return Stack(
              children: [
                Positioned.fill(
                  child: VectorGraphic(
                    loader: AssetBytesLoader(AssetPaths.scene(scene.art)),
                    fit: BoxFit.fill,
                    semanticsLabel: scene.art,
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: SceneLightPainter(
                      lamps: lamps,
                      radius: AppSizes.sceneGlowRadius * perMetre,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: SceneWiresPainter(
                      wires: WirePaint(
                        geometry: LaneGeometry(
                          lanes,
                          spacing: AppSizes.laneSpacing,
                        ),
                        width: AppSizes.sceneWireWidth * perMetre,
                        dash: AppSizes.sceneDash * perMetre,
                        gap: AppSizes.sceneDashGap * perMetre,
                      ),
                      routes: routes,
                      roles: roles,
                      at: at,
                    ),
                  ),
                ),
                for (final f in fittings)
                  if (_node(f) case final p?) _placed(f, at(p), perUnit),
              ],
            );
          },
        ),
      ),
    );
  }

  LanePoint? _node(Fitting f) => switch (lanes.ports[f.anchor]) {
    null => null,
    final id => lanes.nodes[id],
  };

  /// The fitting's art with its anchor point on [centre].
  Widget _placed(Fitting f, Offset centre, double perUnit) {
    final (art, size, anchor) = _artFor(f.kind);
    final open = f.id == openFittingId;
    final pad = AppSizes.sceneFocusPadding * perUnit;
    final lamp = f.kind.load != null;
    final height = lamp
        ? (AppSizes.sceneBulbOffset.dy + AppSizes.sceneBulbSize.height)
        : size.height;
    final topLeft = centre - anchor * perUnit;
    return Positioned(
      left: topLeft.dx - pad,
      top: topLeft.dy - pad,
      width: size.width * perUnit + pad * 2,
      height: height * perUnit + pad * 2,
      child: Semantics(
        button: true,
        selected: open,
        label: f.id,
        excludeSemantics: true,
        child: GestureDetector(
          key: ValueKey('scene-fitting-${f.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => onOpen(f.id),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: open ? SceneColors.focusFill : null,
              borderRadius: BorderRadius.circular(pad * 2),
              border: open
                  ? Border.all(color: SceneColors.focus, width: pad * 0.75)
                  : null,
            ),
            child: Padding(
              padding: EdgeInsets.all(pad),
              child: Stack(
                children: [
                  if (lamp)
                    Positioned(
                      left: AppSizes.sceneBulbOffset.dx * perUnit,
                      top: AppSizes.sceneBulbOffset.dy * perUnit,
                      width: AppSizes.sceneBulbSize.width * perUnit,
                      height: AppSizes.sceneBulbSize.height * perUnit,
                      child: CustomPaint(
                        painter: SceneBulbPainter(lit: _isLit(f.id)),
                      ),
                    ),
                  Positioned(
                    left: 0,
                    top: 0,
                    width: size.width * perUnit,
                    height: size.height * perUnit,
                    child: VectorGraphic(
                      loader: AssetBytesLoader(art),
                      fit: BoxFit.fill,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Art, size and anchor (where the lane node sits) for each kind, in
  /// design units.
  static (String, Size, Offset) _artFor(FittingKind kind) {
    if (kind.load != null) {
      return (
        AssetPaths.fittingRose,
        AppSizes.sceneRoseSize,
        AppSizes.sceneRoseCentre,
      );
    }
    if (kind == FittingKinds.db) {
      return (
        AssetPaths.fittingDb,
        AppSizes.sceneDbSize,
        AppSizes.sceneDbSize.center(Offset.zero),
      );
    }
    // Switches, and any wall box without its own art yet.
    return (
      AssetPaths.fittingSwitch,
      AppSizes.sceneSwitchSize,
      AppSizes.sceneSwitchSize.center(Offset.zero),
    );
  }
}

/// The dusk wash while every lamp is off, or a warm glow round each lit
/// lamp.
class SceneLightPainter extends CustomPainter {
  const SceneLightPainter({required this.lamps, required this.radius});

  final List<Offset> lamps;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (lamps.isEmpty) {
      canvas.drawRect(Offset.zero & size, Paint()..color = SceneColors.dim);
      return;
    }
    for (final c in lamps) {
      final rect = Rect.fromCircle(center: c, radius: radius);
      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [SceneColors.glow, SceneColors.glow.withValues(alpha: 0)],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(SceneLightPainter old) =>
      old.radius != radius || !_same(old.lamps, lamps);

  static bool _same(List<Offset> a, List<Offset> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The laid wires over the scene.
class SceneWiresPainter extends CustomPainter {
  const SceneWiresPainter({
    required this.wires,
    required this.routes,
    this.roles = const {},
    required this.at,
  });

  final WirePaint wires;
  final List<RoutedWire> routes;
  final Map<Wire, WireRole> roles;
  final Offset Function(LanePoint) at;

  @override
  void paint(Canvas canvas, Size size) =>
      wires.paint(canvas, routes, roles, at);

  @override
  bool shouldRepaint(SceneWiresPainter old) =>
      old.routes != routes || old.roles != roles;
}
