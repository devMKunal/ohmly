import '../model/fitting.dart';
import '../model/fitting_kind.dart';
import '../model/scenario.dart';
import '../model/wire.dart';
import '../model/wiring.dart';
import '../routing/lane_map.dart';
import '../walk/walk.dart';
import 'scene_ref.dart';

/// One level as authored in a level file: fittings, given wires, the Walk ·
/// Test rules, par and the lane map. The app and the level tools both read
/// levels through [Level.fromJson], so they can never disagree.
final class Level {
  Level({
    required this.id,
    required this.title,
    required List<Fitting> fittings,
    required this.given,
    List<Scenario> scenarios = const [],
    List<ToggleCheck> toggles = const [],
    this.safety = SafetyRule.warn,
    this.par = 0,
    this.lanes,
    this.scene,
    this.walk,
  }) : fittings = List.unmodifiable(fittings),
       scenarios = List.unmodifiable(scenarios),
       toggles = List.unmodifiable(toggles);

  /// Reads a level file object.
  ///
  /// Fields: `id`, `title` (defaults to the id), `fittings`
  /// `[{id, kind, at}]`, `given` `[["db.P", "s1.C"]]`, `scenarios`
  /// `[{switches, expect}]`, `toggles` `[{load, switches}]`,
  /// `rules.switchOnPhase` (`warn`/`fail`), `par`, and `lanes` with nodes
  /// `{id: [x, y]}`, edges `[a, b, tracks, awayX, awayY]` and ports
  /// `{anchor: node}`, `scene` `{art, size: [w, h]}` in metres, and `walk`
  /// `{kind, steps, path}` (see [Walk]).
  ///
  /// Throws [FormatException] for anything missing, mistyped or unknown.
  factory Level.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! String) throw const FormatException('Level needs an id');
    try {
      final rules = (json['rules'] as Map<String, Object?>?) ?? const {};
      return Level(
        id: id,
        title: (json['title'] as String?) ?? id,
        fittings: [
          for (final f in _list<Map<String, Object?>>(json['fittings']!))
            Fitting(
              id: f['id']! as String,
              kind: FittingKinds.of(f['kind']! as String),
              anchor: f['at']! as String,
            ),
        ],
        given: Wiring(
          given: [
            for (final p in _list<List<Object?>>(json['given'] ?? const []))
              Wire.parse(p[0]! as String, p[1]! as String),
          ],
        ),
        scenarios: [
          for (final s in _list<Map<String, Object?>>(
            json['scenarios'] ?? const [],
          ))
            Scenario(
              switches: (s['switches']! as Map<String, Object?>).map(
                (k, v) => MapEntry(k, v! as int),
              ),
              expect: (s['expect']! as Map<String, Object?>).map(
                (k, v) => MapEntry(k, ExpectedLoad.parse(v! as String)),
              ),
            ),
        ],
        toggles: [
          for (final t in _list<Map<String, Object?>>(
            json['toggles'] ?? const [],
          ))
            ToggleCheck(
              load: t['load']! as String,
              switches: _list<String>(t['switches']!),
            ),
        ],
        safety: SafetyRule.parse(
          (rules['switchOnPhase'] as String?) ?? SafetyRule.warn.name,
        ),
        par: (json['par'] as int?) ?? 0,
        lanes: switch (json['lanes']) {
          null => null,
          final Map<String, Object?> l => _lanes(l),
          _ => throw const FormatException('lanes must be an object'),
        },
        scene: switch (json['scene']) {
          null => null,
          final Map<String, Object?> sc => _scene(sc),
          _ => throw const FormatException('scene must be an object'),
        },
        walk: switch (json['walk']) {
          null => null,
          final Map<String, Object?> w => _walk(w),
          _ => throw const FormatException('walk must be an object'),
        },
      ).._checkWalk();
    } on FormatException catch (e) {
      throw FormatException('Level $id: ${e.message}');
    } on ArgumentError catch (e) {
      throw FormatException('Level $id: ${e.message}');
    } on TypeError catch (e) {
      throw FormatException('Level $id: bad field ($e)');
    }
  }

  final String id;

  /// Shown in lists. Level files will hold an l10n key here.
  final String title;
  final List<Fitting> fittings;

  /// The wires already in the room when the level opens.
  final Wiring given;
  final List<Scenario> scenarios;
  final List<ToggleCheck> toggles;
  final SafetyRule safety;

  /// Fewest wires the player must place (the solver checks it).
  final int par;
  final LaneMap? lanes;

  /// The painted room, or null for a level without art yet.
  final SceneRef? scene;

  /// The Walk · Test walk (staircase, corridor and godown levels), or null
  /// to test the cases without a walker.
  final Walk? walk;

  /// The walk may only flip this room's switches.
  void _checkWalk() {
    final w = walk;
    if (w == null) return;
    for (final id in w.steps) {
      final f = fittings.where((f) => f.id == id).firstOrNull;
      if (f == null || !f.kind.isSwitch) {
        throw FormatException('walk flips $id, which is not a switch here');
      }
    }
  }

  /// `{kind, steps: [id], path: [[x, y] or [x, y, id]]}`; the path's stops
  /// must flip exactly [steps], in order.
  static Walk _walk(Map<String, Object?> json) {
    double n(Object? v) => (v! as num).toDouble();
    final walk = Walk(
      kind: WalkKind.parse(json['kind']! as String),
      path: [
        for (final p in _list<List<Object?>>(json['path']!))
          WalkPoint(
            LanePoint(n(p[0]), n(p[1])),
            flip: p.length > 2 ? p[2]! as String : null,
          ),
      ],
    );
    final steps = _list<String>(json['steps']!);
    if (steps.join(',') != walk.steps.join(',')) {
      throw FormatException(
        'walk steps $steps differ from the path stops ${walk.steps}',
      );
    }
    return walk;
  }

  static List<T> _list<T>(Object value) => (value as List<Object?>).cast<T>();

  static SceneRef _scene(Map<String, Object?> json) {
    final size = json['size']! as List<Object?>;
    final w = (size[0]! as num).toDouble();
    final h = (size[1]! as num).toDouble();
    if (w <= 0 || h <= 0) throw const FormatException('scene size must be > 0');
    return SceneRef(art: json['art']! as String, width: w, height: h);
  }

  static LaneMap _lanes(Map<String, Object?> json) {
    double n(Object? v) => (v! as num).toDouble();
    return LaneMap(
      nodes: (json['nodes']! as Map<String, Object?>).map((id, xy) {
        final p = xy! as List<Object?>;
        return MapEntry(id, LanePoint(n(p[0]), n(p[1])));
      }),
      edges: [
        for (final e in _list<List<Object?>>(json['edges']!))
          LaneEdge(
            e[0]! as String,
            e[1]! as String,
            tracks: e[2]! as int,
            away: LanePoint(n(e[3]), n(e[4])),
          ),
      ],
      ports: (json['ports']! as Map<String, Object?>).map(
        (k, v) => MapEntry(k, v! as String),
      ),
    );
  }
}
