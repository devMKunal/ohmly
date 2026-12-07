import '../level/level.dart';
import '../model/fitting.dart';
import '../model/fitting_kind.dart';
import '../model/scenario.dart';
import '../model/terminal.dart';
import '../model/wire.dart';
import '../model/wiring.dart';
import '../routing/lane_map.dart';
import '../walk/walk.dart';
import 'edit_outcome.dart';
import 'level_edit.dart';

/// Applies level editor edits. Pure: the same level and edit always give
/// the same outcome, and a refused edit leaves the level as it was.
///
/// Edits keep the level consistent (a lane only joins nodes that exist,
/// tests and the walk only name fittings that exist), so whatever the
/// author does, the level can be written to a file and checked. Points are
/// rounded to the centimetre and kept inside the scene.
final class LevelEditor {
  const LevelEditor();

  /// Ids for new fittings: `db`, then `s1`, `lamp1` and so on.
  static const idPrefixes = {
    'db': 'db',
    'lamp': 'lamp',
    'fan': 'fan',
    'socket': 'socket',
    'socket_plugged': 'socket',
    'junction': 'jb',
    'switch1': 's',
    'switch2': 's',
    'intermediate': 's',
    'fuse': 'fuse',
  };

  /// Prefix for plain lane nodes.
  static const nodePrefix = 'n';

  static final _idPattern = RegExp(r'^[a-z0-9_]+$');

  EditOutcome apply(Level level, LevelEdit edit) => switch (edit) {
    AddFitting(:final kind, :final at) => _addFitting(level, kind, at),
    MoveFitting(:final fittingId, :final to) => _moveFitting(
      level,
      fittingId,
      to,
    ),
    RemoveFitting(:final fittingId) => _removeFitting(level, fittingId),
    AddLaneNode(:final at) => _addNode(level, at),
    MoveLaneNode(:final nodeId, :final to) => _moveNode(level, nodeId, to),
    RemoveLaneNode(:final nodeId) => _removeNode(level, nodeId),
    ConnectLanes(:final a, :final b, :final tracks) => _connect(
      level,
      a,
      b,
      tracks,
    ),
    FlipLaneSide(:final a, :final b) => _changeLane(
      level,
      a,
      b,
      (e) => LaneEdge(
        e.a,
        e.b,
        tracks: e.tracks,
        away: LanePoint(0.0 - e.away.x, 0.0 - e.away.y),
      ),
    ),
    SetLaneTracks(:final a, :final b, :final tracks) =>
      tracks < 1
          ? const Refused(EditRefusal.badTracks)
          : _changeLane(
              level,
              a,
              b,
              (e) => LaneEdge(e.a, e.b, tracks: tracks, away: e.away),
            ),
    RemoveLane(:final a, :final b) => _changeLane(level, a, b, (_) => null),
    AddGivenWire(:final wire) => _addGiven(level, wire),
    RemoveGivenWire(:final wire) =>
      level.given.given.contains(wire)
          ? Edited(
              level.copyWith(
                given: Wiring(given: level.given.given.where((w) => w != wire)),
              ),
            )
          : const Refused(EditRefusal.noSuchItem),
    AddWalkPoint(:final at, :final flip, :final kind) => _addWalkPoint(
      level,
      at,
      flip,
      kind,
    ),
    MoveWalkPoint(:final index, :final to) => _moveWalkPoint(level, index, to),
    RemoveWalkPoint(:final index) => _removeWalkPoint(level, index),
    SetWalkKind(:final kind) => switch (level.walk) {
      null => const Refused(EditRefusal.noWalk),
      final w => Edited(
        level.copyWith(
          walk: Walk(kind: kind, path: w.path),
        ),
      ),
    },
    ClearWalk() =>
      level.walk == null
          ? const Refused(EditRefusal.noWalk)
          : Edited(level.copyWith(clearWalk: true)),
    AddToggle(:final load, :final switches) => _addToggle(
      level,
      load,
      switches,
    ),
    RemoveToggle(:final index) =>
      _inRange(index, level.toggles.length)
          ? Edited(level.copyWith(toggles: [...level.toggles]..removeAt(index)))
          : const Refused(EditRefusal.noSuchItem),
    AddScenario(:final scenario) => _addScenario(level, scenario),
    RemoveScenario(:final index) =>
      _inRange(index, level.scenarios.length)
          ? Edited(
              level.copyWith(scenarios: [...level.scenarios]..removeAt(index)),
            )
          : const Refused(EditRefusal.noSuchItem),
    SetLevelInfo(:final id, :final title, :final par, :final safety) =>
      !_idPattern.hasMatch(id)
          ? const Refused(EditRefusal.badId)
          : par < 0
          ? const Refused(EditRefusal.badPar)
          : Edited(
              level.copyWith(
                id: id,
                title: title.trim().isEmpty ? id : title.trim(),
                par: par,
                safety: safety,
              ),
            ),
    SetSolution(:final solution) => Edited(level.copyWith(solution: solution)),
    SetScene(:final scene) => Edited(
      scene == null
          ? level.copyWith(clearScene: true)
          : level.copyWith(scene: scene),
    ),
  };

  // Fittings.

  EditOutcome _addFitting(Level level, FittingKind kind, LanePoint at) {
    final lanes = _lanes(level);
    final id = _freeId(idPrefixes[kind.id] ?? kind.id, {
      for (final f in level.fittings) f.id,
    }, bareFirst: kind.isSupply);
    final node = lanes.nodes.containsKey(id)
        ? _freeId('${id}_', lanes.nodes.keys.toSet())
        : id;
    final anchor = lanes.ports.containsKey(id)
        ? _freeId('${id}_at', lanes.ports.keys.toSet())
        : id;
    return Edited(
      level.copyWith(
        fittings: [
          ...level.fittings,
          Fitting(id: id, kind: kind, anchor: anchor),
        ],
        lanes: LaneMap(
          nodes: {...lanes.nodes, node: _place(level, at)},
          edges: lanes.edges,
          ports: {...lanes.ports, anchor: node},
        ),
      ),
    );
  }

  EditOutcome _moveFitting(Level level, String id, LanePoint to) {
    final node = switch (_fitting(level, id)) {
      null => null,
      final f => level.lanes?.ports[f.anchor],
    };
    if (node == null) return const Refused(EditRefusal.unknownFitting);
    return _moveNode(level, node, to);
  }

  EditOutcome _removeFitting(Level level, String id) {
    final fitting = _fitting(level, id);
    if (fitting == null) return const Refused(EditRefusal.unknownFitting);
    final lanes = _lanes(level);
    final node = lanes.ports[fitting.anchor];
    final ports = {...lanes.ports}..remove(fitting.anchor);
    final keepNode =
        node == null ||
        ports.containsValue(node) ||
        lanes.edgesAt(node).isNotEmpty;
    final walk = level.walk;
    return Edited(
      level.copyWith(
        fittings: [
          for (final f in level.fittings)
            if (f.id != id) f,
        ],
        given: Wiring(
          given: level.given.given.where(
            (w) => w.a.fittingId != id && w.b.fittingId != id,
          ),
        ),
        solution: [
          for (final w in level.solution)
            if (w.a.fittingId != id && w.b.fittingId != id) w,
        ],
        toggles: [
          for (final t in level.toggles)
            if (t.load != id && t.switches.any((s) => s != id))
              ToggleCheck(
                load: t.load,
                switches: t.switches.where((s) => s != id),
              ),
        ],
        scenarios: [for (final s in level.scenarios) ?_without(s, id)],
        lanes: LaneMap(
          nodes: {
            for (final MapEntry(:key, :value) in lanes.nodes.entries)
              if (keepNode || key != node) key: value,
          },
          edges: lanes.edges,
          ports: ports,
        ),
        walk: walk == null
            ? null
            : Walk(
                kind: walk.kind,
                path: [
                  for (final p in walk.path) p.flip == id ? WalkPoint(p.at) : p,
                ],
              ),
      ),
    );
  }

  /// [s] without fitting [id]; null when nothing is left to expect.
  static Scenario? _without(Scenario s, String id) {
    final expect = {...s.expect}..remove(id);
    if (expect.isEmpty) return null;
    return Scenario(switches: {...s.switches}..remove(id), expect: expect);
  }

  // Lanes.

  EditOutcome _addNode(Level level, LanePoint at) {
    final lanes = _lanes(level);
    final id = _freeId(nodePrefix, lanes.nodes.keys.toSet());
    return Edited(
      level.copyWith(
        lanes: LaneMap(
          nodes: {...lanes.nodes, id: _place(level, at)},
          edges: lanes.edges,
          ports: lanes.ports,
        ),
      ),
    );
  }

  EditOutcome _moveNode(Level level, String id, LanePoint to) {
    final lanes = _lanes(level);
    if (!lanes.nodes.containsKey(id)) {
      return const Refused(EditRefusal.unknownNode);
    }
    return Edited(
      level.copyWith(
        lanes: LaneMap(
          nodes: {...lanes.nodes, id: _place(level, to)},
          edges: lanes.edges,
          ports: lanes.ports,
        ),
      ),
    );
  }

  EditOutcome _removeNode(Level level, String id) {
    final lanes = _lanes(level);
    if (!lanes.nodes.containsKey(id)) {
      return const Refused(EditRefusal.unknownNode);
    }
    if (lanes.ports.containsValue(id)) {
      return const Refused(EditRefusal.nodeInUse);
    }
    return Edited(
      level.copyWith(
        lanes: LaneMap(
          nodes: {...lanes.nodes}..remove(id),
          edges: [
            for (final e in lanes.edges)
              if (e.a != id && e.b != id) e,
          ],
          ports: lanes.ports,
        ),
      ),
    );
  }

  EditOutcome _connect(Level level, String a, String b, int tracks) {
    final lanes = _lanes(level);
    if (a == b) return const Refused(EditRefusal.sameNode);
    final pa = lanes.nodes[a];
    final pb = lanes.nodes[b];
    if (pa == null || pb == null) return const Refused(EditRefusal.unknownNode);
    if (lanes.edges.any((e) => e.joins(a, b))) {
      return const Refused(EditRefusal.laneExists);
    }
    if (tracks < 1) return const Refused(EditRefusal.badTracks);
    return Edited(
      level.copyWith(
        lanes: LaneMap(
          nodes: lanes.nodes,
          edges: [
            ...lanes.edges,
            LaneEdge(a, b, tracks: tracks, away: defaultAway(pa, pb)),
          ],
          ports: lanes.ports,
        ),
      ),
    );
  }

  /// The unit side a new lane stacks its tracks to: down for a level lane
  /// (off the ceiling), right for an upright one, and for a sloping lane
  /// the perpendicular that leans the same way.
  static LanePoint defaultAway(LanePoint a, LanePoint b) {
    final d = b - a;
    final length = d.length;
    if (length == 0) return const LanePoint(0, -1);
    var away = LanePoint(-d.y / length, d.x / length);
    if (away.y > 0 || (away.y == 0 && away.x < 0)) away = away * -1;
    // Avoid -0.0 in files.
    return LanePoint(away.x + 0.0, away.y + 0.0);
  }

  EditOutcome _changeLane(
    Level level,
    String a,
    String b,
    LaneEdge? Function(LaneEdge) change,
  ) {
    final lanes = _lanes(level);
    if (!lanes.edges.any((e) => e.joins(a, b))) {
      return const Refused(EditRefusal.unknownLane);
    }
    return Edited(
      level.copyWith(
        lanes: LaneMap(
          nodes: lanes.nodes,
          edges: [
            for (final e in lanes.edges)
              if (!e.joins(a, b)) e else ?change(e),
          ],
          ports: lanes.ports,
        ),
      ),
    );
  }

  // Given wires.

  EditOutcome _addGiven(Level level, Wire wire) {
    bool known(TerminalRef t) =>
        _fitting(level, t.fittingId)?.kind.hasTerminal(t.terminal) ?? false;
    if (!known(wire.a) || !known(wire.b)) {
      return const Refused(EditRefusal.unknownTerminal);
    }
    if (level.given.given.contains(wire)) {
      return const Refused(EditRefusal.wireExists);
    }
    return Edited(
      level.copyWith(given: Wiring(given: [...level.given.given, wire])),
    );
  }

  // Walk.

  EditOutcome _addWalkPoint(
    Level level,
    LanePoint at,
    String? flip,
    WalkKind kind,
  ) {
    if (flip != null && !(_fitting(level, flip)?.kind.isSwitch ?? false)) {
      return const Refused(EditRefusal.notASwitch);
    }
    final walk = level.walk;
    if (walk == null && flip != null) {
      return const Refused(EditRefusal.walkStartsAtStop);
    }
    final point = WalkPoint(_place(level, at), flip: flip);
    return Edited(
      level.copyWith(
        walk: Walk(kind: walk?.kind ?? kind, path: [...?walk?.path, point]),
      ),
    );
  }

  EditOutcome _moveWalkPoint(Level level, int index, LanePoint to) {
    final walk = level.walk;
    if (walk == null) return const Refused(EditRefusal.noWalk);
    if (!_inRange(index, walk.path.length)) {
      return const Refused(EditRefusal.noSuchItem);
    }
    final path = [...walk.path];
    path[index] = WalkPoint(_place(level, to), flip: path[index].flip);
    return Edited(
      level.copyWith(
        walk: Walk(kind: walk.kind, path: path),
      ),
    );
  }

  EditOutcome _removeWalkPoint(Level level, int index) {
    final walk = level.walk;
    if (walk == null) return const Refused(EditRefusal.noWalk);
    if (!_inRange(index, walk.path.length)) {
      return const Refused(EditRefusal.noSuchItem);
    }
    final path = [...walk.path]..removeAt(index);
    if (path.isEmpty) return Edited(level.copyWith(clearWalk: true));
    if (path.first.isStop) return const Refused(EditRefusal.walkStartsAtStop);
    return Edited(
      level.copyWith(
        walk: Walk(kind: walk.kind, path: path),
      ),
    );
  }

  // Tests.

  EditOutcome _addToggle(Level level, String load, List<String> switches) {
    if (_fitting(level, load)?.kind.load == null) {
      return const Refused(EditRefusal.notALoad);
    }
    if (switches.isEmpty ||
        switches.any((s) => !(_fitting(level, s)?.kind.isSwitch ?? false))) {
      return const Refused(EditRefusal.notASwitch);
    }
    return Edited(
      level.copyWith(
        toggles: [
          ...level.toggles,
          ToggleCheck(load: load, switches: switches),
        ],
      ),
    );
  }

  EditOutcome _addScenario(Level level, Scenario scenario) {
    if (scenario.expect.isEmpty) return const Refused(EditRefusal.emptyCase);
    for (final MapEntry(key: id, value: position)
        in scenario.switches.entries) {
      final kind = _fitting(level, id)?.kind;
      if (kind == null || !kind.isSwitch) {
        return const Refused(EditRefusal.notASwitch);
      }
      if (position < 0 || position >= kind.stateCount) {
        return const Refused(EditRefusal.badPosition);
      }
    }
    if (scenario.expect.keys.any(
      (id) => _fitting(level, id)?.kind.load == null,
    )) {
      return const Refused(EditRefusal.notALoad);
    }
    return Edited(level.copyWith(scenarios: [...level.scenarios, scenario]));
  }

  // Helpers.

  static Fitting? _fitting(Level level, String id) =>
      level.fittings.where((f) => f.id == id).firstOrNull;

  static LaneMap _lanes(Level level) =>
      level.lanes ?? LaneMap(nodes: const {}, edges: const [], ports: const {});

  static bool _inRange(int index, int length) => index >= 0 && index < length;

  /// [p] rounded to the centimetre and kept inside the scene, if any.
  static LanePoint _place(Level level, LanePoint p) {
    double cm(double v) => (v * 100).round() / 100;
    final scene = level.scene;
    if (scene == null) return LanePoint(cm(p.x), cm(p.y));
    return LanePoint(
      cm(p.x.clamp(0, scene.width)),
      cm(p.y.clamp(0, scene.height)),
    );
  }

  /// `prefix1`, `prefix2`, ... (or the bare prefix first) not in [taken].
  static String _freeId(
    String prefix,
    Set<String> taken, {
    bool bareFirst = false,
  }) {
    if (bareFirst && !taken.contains(prefix)) return prefix;
    for (var n = bareFirst ? 2 : 1; ; n++) {
      if (!taken.contains('$prefix$n')) return '$prefix$n';
    }
  }
}
