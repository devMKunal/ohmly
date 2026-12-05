import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:vector_graphics/vector_graphics.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_theme.dart';
import 'current_pulse.dart';
import 'scene_bulb.dart';
import 'scene_switch.dart';
import 'short_flash.dart';
import 'wire_paint.dart';

/// The painted room: the scene art (SVG), the laid wires, and each fitting
/// sitting on its lane node. Tapping a fitting opens its close-up. Lamps
/// glow when the circuit lights them; while every lamp is off the room
/// sits in the dusk wash from the design. After an MCB trip the room goes
/// dark, the DB lever drops and the short flashes with a spark. [overlay]
/// draws on top in scene space (the walker).
class RoomSceneView extends StatelessWidget {
  const RoomSceneView({
    super.key,
    required this.scene,
    required this.lanes,
    required this.fittings,
    required this.routes,
    this.roles = const {},
    this.live = const {},
    required this.loads,
    required this.openFittingId,
    required this.onOpen,
    this.switchStates = const {},
    this.onFlip,
    this.tripped = false,
    this.short = const [],
    this.sparkAt,
    this.pulseSlowdown = 1,
    this.overlay,
  });

  final SceneRef scene;
  final LaneMap lanes;
  final List<Fitting> fittings;
  final List<RoutedWire> routes;

  /// Which wires are neutral; others are drawn as phase.
  final Map<Wire, WireRole> roles;

  /// Wires carrying current, each with the end the current enters from.
  final Map<Wire, TerminalRef> live;
  final Map<String, LoadState> loads;
  final String? openFittingId;
  final ValueChanged<String> onOpen;

  /// Switch positions, shown on each plate's rocker.
  final Map<String, int> switchStates;

  /// Flips a switch from the button beside it; null shows no buttons
  /// (the close-up's thumbnail).
  final ValueChanged<String>? onFlip;

  /// The MCB has tripped: lever down, room dark.
  final bool tripped;

  /// The wires of the short, flashing while [tripped].
  final List<Wire> short;

  /// The fitting where the spark bursts, if any.
  final String? sparkAt;

  /// Current pulses run this many times slower (slow replay).
  final int pulseSlowdown;

  /// Painted over the room, given the scene-to-pixel mapping and the
  /// pixels per metre.
  final Widget Function(Offset Function(LanePoint) at, double perMetre)?
  overlay;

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

            final wires = WirePaint(
              geometry: LaneGeometry(lanes, spacing: AppSizes.laneSpacing),
              width: AppSizes.sceneWireWidth * perMetre,
              dash: AppSizes.sceneDash * perMetre,
              gap: AppSizes.sceneDashGap * perMetre,
              pulseSpacing: AppSizes.scenePulseSpacing * perMetre,
              pulseLength: AppSizes.scenePulseLength * perMetre,
            );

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
                      tripped: tripped,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CurrentPulse(
                    running: live.isNotEmpty,
                    period: AppDurations.currentPulse * pulseSlowdown,
                    builder: (context, pulse) => CustomPaint(
                      painter: SceneWiresPainter(
                        wires: wires,
                        routes: routes,
                        roles: roles,
                        live: live,
                        pulse: pulse,
                        at: at,
                      ),
                    ),
                  ),
                ),
                for (final f in fittings)
                  if (_node(f) case final p?) _placed(f, at(p), perUnit),
                if (tripped && short.isNotEmpty)
                  Positioned.fill(
                    child: ShortFlash(
                      wires: wires,
                      routes: routes,
                      short: short,
                      at: at,
                      spark: switch (_nodeOf(sparkAt)) {
                        null => null,
                        final p => at(p),
                      },
                      sparkRadius: AppSizes.sparkRadius * perMetre,
                    ),
                  ),
                if (overlay case final draw?)
                  Positioned.fill(
                    child: IgnorePointer(child: draw(at, perMetre)),
                  ),
                if (onFlip case final flip?)
                  for (final f in fittings)
                    if (f.kind.isSwitch)
                      if (_node(f) case final p?)
                        _flipButton(f, at(p), perUnit, box.maxWidth, flip),
              ],
            );
          },
        ),
      ),
    );
  }

  bool _isOn(String switchId) => (switchStates[switchId] ?? 0) != 0;

  /// The flip button beside a switch plate, on the side with more room.
  Widget _flipButton(
    Fitting f,
    Offset centre,
    double perUnit,
    double width,
    ValueChanged<String> flip,
  ) {
    final reach =
        (AppSizes.sceneSwitchSize.width / 2 +
            AppSizes.sceneFlipGap +
            AppSizes.sceneFlipDiameter / 2) *
        perUnit;
    final side = centre.dx < width / 2 ? 1 : -1;
    final at = centre + Offset(side * reach, 0);
    final diameter = AppSizes.sceneFlipDiameter * perUnit;
    final hit = diameter < AppSizes.minTapTarget
        ? AppSizes.minTapTarget
        : diameter;
    return Positioned(
      left: at.dx - hit / 2,
      top: at.dy - hit / 2,
      width: hit,
      height: hit,
      child: SceneFlipButton(
        switchId: f.id,
        on: _isOn(f.id),
        diameter: diameter,
        onFlip: () => flip(f.id),
      ),
    );
  }

  LanePoint? _node(Fitting f) => switch (lanes.ports[f.anchor]) {
    null => null,
    final id => lanes.nodes[id],
  };

  LanePoint? _nodeOf(String? fittingId) =>
      switch (fittings.where((f) => f.id == fittingId).firstOrNull) {
        null => null,
        final f => _node(f),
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
                  if (f.kind.isSwitch)
                    Positioned(
                      left: 0,
                      top: 0,
                      width: size.width * perUnit,
                      height: size.height * perUnit,
                      child: CustomPaint(
                        painter: RockerPainter(on: _isOn(f.id)),
                      ),
                    ),
                  if (f.kind.isSupply)
                    Positioned(
                      left: 0,
                      top: 0,
                      width: size.width * perUnit,
                      height: size.height * perUnit,
                      child: McbLever(tripped: tripped, perUnit: perUnit),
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

/// The dusk wash while every lamp is off, a darker one after an MCB trip,
/// or a warm glow round each lit lamp.
class SceneLightPainter extends CustomPainter {
  const SceneLightPainter({
    required this.lamps,
    required this.radius,
    this.tripped = false,
  });

  final List<Offset> lamps;
  final double radius;

  /// The MCB tripped: the room is darker than the dusk wash.
  final bool tripped;

  @override
  void paint(Canvas canvas, Size size) {
    if (tripped) {
      canvas.drawRect(Offset.zero & size, Paint()..color = SceneColors.tripped);
      return;
    }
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
      old.radius != radius ||
      old.tripped != tripped ||
      !_same(old.lamps, lamps);

  static bool _same(List<Offset> a, List<Offset> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The laid wires over the scene; repaints on every [pulse] tick.
class SceneWiresPainter extends CustomPainter {
  SceneWiresPainter({
    required this.wires,
    required this.routes,
    this.roles = const {},
    this.live = const {},
    this.pulse,
    required this.at,
  }) : super(repaint: pulse);

  final WirePaint wires;
  final List<RoutedWire> routes;
  final Map<Wire, WireRole> roles;
  final Map<Wire, TerminalRef> live;
  final Animation<double>? pulse;
  final Offset Function(LanePoint) at;

  @override
  void paint(Canvas canvas, Size size) =>
      wires.paint(canvas, routes, roles, at, live: live, pulse: pulse?.value);

  @override
  bool shouldRepaint(SceneWiresPainter old) =>
      old.routes != routes ||
      old.roles != roles ||
      old.live != live ||
      old.pulse != pulse;
}
