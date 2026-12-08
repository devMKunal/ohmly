import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:vector_graphics/vector_graphics.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_theme.dart';
import 'current_pulse.dart';
import 'scene_bulb.dart';
import 'scene_switch.dart';
import 'scene_tap_areas.dart';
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

            List<Offset> glowing(LoadState state) => [
              for (final f in fittings)
                if (f.kind.load != null && loads[f.id] == state)
                  if (_node(f) case final p?)
                    at(p) + AppSizes.sceneGlowCentre * perUnit,
            ];
            final lamps = glowing(LoadState.bright);
            final dimLamps = glowing(LoadState.dim);

            final placed = [
              for (final f in fittings)
                if (_node(f) case final p?) (f, _drawnRect(f, at(p), perUnit)),
            ];
            final flips = onFlip == null
                ? const <String, Rect>{}
                : _flipRects(placed, perUnit, box.maxWidth);
            final hit = SceneTapAreas.resolve({
              for (final (f, drawn) in placed) 'fitting:${f.id}': drawn,
              for (final MapEntry(:key, :value) in flips.entries)
                'flip:$key': value,
            }, minSize: AppSizes.minTapTarget);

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
                      dimLamps: dimLamps,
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
                for (final (f, drawn) in placed)
                  _placed(f, drawn, hit['fitting:${f.id}']!, perUnit),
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
                  for (final MapEntry(key: id, value: drawn) in flips.entries)
                    _flipButton(id, drawn, hit['flip:$id']!, flip),
              ],
            );
          },
        ),
      ),
    );
  }

  bool _isOn(String switchId) => (switchStates[switchId] ?? 0) != 0;

  /// Where each switch's flip button is drawn: beside the plate on the
  /// side with more room, else the other side, else under the plate,
  /// whichever leaves a full [AppSizes.minTapTarget] clear of every other
  /// fitting and button (a wide room packs switches close together).
  Map<String, Rect> _flipRects(
    List<(Fitting, Rect)> placed,
    double perUnit,
    double width,
  ) {
    final diameter = AppSizes.sceneFlipDiameter * perUnit;
    final reach =
        (AppSizes.sceneSwitchSize.width / 2 +
            AppSizes.sceneFlipGap +
            AppSizes.sceneFlipDiameter / 2) *
        perUnit;
    final below =
        (AppSizes.sceneSwitchSize.height / 2 +
            AppSizes.sceneFlipGap +
            AppSizes.sceneFlipDiameter / 2) *
        perUnit;
    final chosen = <String, Rect>{};
    bool clear(Offset c, String own) {
      final area = Rect.fromCenter(
        center: c,
        width: AppSizes.minTapTarget,
        height: AppSizes.minTapTarget,
      );
      return placed.every((p) => p.$1.id == own || !p.$2.overlaps(area)) &&
          chosen.values.every((r) => !r.inflate(diameter).overlaps(area));
    }

    for (final (f, drawn) in placed) {
      if (!f.kind.isSwitch) continue;
      final centre = drawn.center;
      final side = centre.dx < width / 2 ? 1 : -1;
      final options = [
        centre + Offset(side * reach, 0),
        centre - Offset(side * reach, 0),
      ];
      final fallback =
          centre + Offset(0, math.max(below, AppSizes.minTapTarget));
      final at = options.where((c) => clear(c, f.id)).firstOrNull ?? fallback;
      chosen[f.id] = Rect.fromCircle(center: at, radius: diameter / 2);
    }
    return chosen;
  }

  /// The flip button drawn in [drawn], tappable anywhere in [hit].
  Widget _flipButton(
    String switchId,
    Rect drawn,
    Rect hit,
    ValueChanged<String> flip,
  ) {
    return Positioned.fromRect(
      rect: hit,
      child: SceneFlipButton(
        switchId: switchId,
        on: _isOn(switchId),
        diameter: drawn.width,
        centre: drawn.center - hit.topLeft,
        onFlip: () => flip(switchId),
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

  /// What a fitting draws on the room (its art, or the focus box round it
  /// when open), with its anchor point on [centre].
  Rect _drawnRect(Fitting f, Offset centre, double perUnit) {
    final (_, size, anchor) = _artFor(f.kind);
    final pad = AppSizes.sceneFocusPadding * perUnit;
    final height = f.kind.load != null
        ? (AppSizes.sceneBulbOffset.dy + AppSizes.sceneBulbSize.height)
        : size.height;
    final topLeft = centre - anchor * perUnit;
    return Rect.fromLTWH(
      topLeft.dx - pad,
      topLeft.dy - pad,
      size.width * perUnit + pad * 2,
      height * perUnit + pad * 2,
    );
  }

  /// The fitting's art in [drawn], opening its close-up on a tap anywhere
  /// in [hit].
  Widget _placed(Fitting f, Rect drawn, Rect hit, double perUnit) {
    final (art, size, _) = _artFor(f.kind);
    final open = f.id == openFittingId;
    final pad = AppSizes.sceneFocusPadding * perUnit;
    final lamp = f.kind.load != null;
    return Positioned.fromRect(
      rect: hit,
      child: Semantics(
        button: true,
        selected: open,
        label: f.label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onOpen(f.id),
          child: Stack(
            children: [
              Positioned.fromRect(
                rect: drawn.shift(-hit.topLeft),
                child: DecoratedBox(
                  key: ValueKey('scene-fitting-${f.id}'),
                  decoration: BoxDecoration(
                    color: open ? SceneColors.focusFill : null,
                    borderRadius: BorderRadius.circular(pad * 2),
                    border: open
                        ? Border.all(
                            color: SceneColors.focus,
                            width: pad * 0.75,
                          )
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
                              painter: SceneBulbPainter(
                                state: loads[f.id] ?? LoadState.off,
                              ),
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
            ],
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
    if (kind == FittingKinds.junction) {
      return (
        AssetPaths.fittingJunction,
        AppSizes.sceneJunctionSize,
        AppSizes.sceneJunctionSize.center(Offset.zero),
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
/// or a warm glow round each bright lamp and a small, faint one round each
/// dim lamp.
class SceneLightPainter extends CustomPainter {
  const SceneLightPainter({
    required this.lamps,
    this.dimLamps = const [],
    required this.radius,
    this.tripped = false,
  });

  /// Bright lamps.
  final List<Offset> lamps;

  /// Dim lamps (for example two in series).
  final List<Offset> dimLamps;
  final double radius;

  /// The MCB tripped: the room is darker than the dusk wash.
  final bool tripped;

  @override
  void paint(Canvas canvas, Size size) {
    if (tripped) {
      canvas.drawRect(Offset.zero & size, Paint()..color = SceneColors.tripped);
      return;
    }
    if (lamps.isEmpty && dimLamps.isEmpty) {
      canvas.drawRect(Offset.zero & size, Paint()..color = SceneColors.dim);
      return;
    }
    void glow(Offset c, double r, Color colour) => canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(colors: [colour, colour.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: c, radius: r)),
    );
    for (final c in dimLamps) {
      glow(c, radius * AppSizes.sceneDimGlowScale, SceneColors.glowDim);
    }
    for (final c in lamps) {
      glow(c, radius, SceneColors.glow);
    }
  }

  @override
  bool shouldRepaint(SceneLightPainter old) =>
      old.radius != radius ||
      old.tripped != tripped ||
      !_same(old.lamps, lamps) ||
      !_same(old.dimLamps, dimLamps);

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
