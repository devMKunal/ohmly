import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

const editor = LevelEditor();

Level blank({SceneRef? scene}) => Level(
  id: 'new_level',
  title: 'New level',
  fittings: const [],
  given: Wiring.empty,
  scene: scene,
);

/// Applies [edits] in order and expects each to succeed.
Level edit(Level level, List<LevelEdit> edits) {
  var current = level;
  for (final e in edits) {
    final outcome = editor.apply(current, e);
    expect(outcome, isA<Edited>(), reason: '$e: $outcome');
    current = (outcome as Edited).level;
  }
  return current;
}

EditRefusal refusal(Level level, LevelEdit e) =>
    (editor.apply(level, e) as Refused).reason;

/// A db, two 2-way switches and a lamp, each on its own node.
Level stairs() => edit(blank(), const [
  AddFitting(FittingKinds.db, LanePoint(0.5, 2)),
  AddFitting(FittingKinds.switch2, LanePoint(0.8, 1.2)),
  AddFitting(FittingKinds.switch2, LanePoint(0.8, 3.6)),
  AddFitting(FittingKinds.lamp, LanePoint(2.6, 3.5)),
]);

void main() {
  group('fittings', () {
    test('get the next free id per kind, an anchor and a node', () {
      final level = stairs();
      expect(level.fittings.map((f) => f.id), ['db', 's1', 's2', 'lamp1']);
      expect(level.lanes!.ports, {
        'db': 'db',
        's1': 's1',
        's2': 's2',
        'lamp1': 'lamp1',
      });
      expect(level.lanes!.nodes['s2'], const LanePoint(0.8, 3.6));
    });

    test('a second db is db2', () {
      final level = edit(stairs(), const [
        AddFitting(FittingKinds.db, LanePoint(1, 1)),
      ]);
      expect(level.fittings.last.id, 'db2');
    });

    test('positions round to the centimetre and stay in the scene', () {
      final level = edit(
        blank(scene: const SceneRef(art: 'a', width: 3, height: 4)),
        const [AddFitting(FittingKinds.lamp, LanePoint(3.456, -1))],
      );
      expect(level.lanes!.nodes['lamp1'], const LanePoint(3, 0));
      final moved = edit(level, const [
        MoveFitting('lamp1', LanePoint(1.234, 2.345)),
      ]);
      expect(moved.lanes!.nodes['lamp1'], const LanePoint(1.23, 2.35));
    });

    test('a node name already taken gets a suffix', () {
      final level = edit(blank(), const [
        AddLaneNode(LanePoint(0, 0)),
        AddFitting(FittingKinds.fan, LanePoint(1, 1)),
      ]);
      // n1 is the lane node; the fan is fan1 on node fan1.
      expect(level.lanes!.ports['fan1'], 'fan1');
      final clash = Level(
        id: 'x',
        title: 'x',
        fittings: const [],
        given: Wiring.empty,
        lanes: LaneMap(
          nodes: const {'s1': LanePoint(0, 0)},
          edges: const [],
          ports: const {},
        ),
      );
      final added = edit(clash, const [
        AddFitting(FittingKinds.switch1, LanePoint(1, 1)),
      ]);
      expect(added.lanes!.ports['s1'], 's1_1');
    });

    test('removing one drops what names it', () {
      var level = edit(stairs(), [
        const ConnectLanes('s1', 'db', tracks: 4),
        AddGivenWire(Wire.parse('db.P', 's1.C')),
        const AddToggle('lamp1', ['s1', 's2']),
        const AddScenario(
          Scenario(
            switches: {'s1': 0, 's2': 1},
            expect: {'lamp1': ExpectedLoad.on},
          ),
        ),
        const AddWalkPoint(LanePoint(0.3, 0.2)),
        const AddWalkPoint(LanePoint(1, 0.2), flip: 's1'),
      ]);
      level = edit(level, [
        SetSolution([
          Wire.parse('db.P', 's1.C'),
          Wire.parse('s2.C', 'lamp1.L'),
        ]),
        const RemoveFitting('s1'),
      ]);
      expect(level.fittings.map((f) => f.id), ['db', 's2', 'lamp1']);
      expect(level.given.given, isEmpty);
      expect(level.solution, [Wire.parse('s2.C', 'lamp1.L')]);
      expect(level.toggles.single.switches, ['s2']);
      expect(level.scenarios.single.switches, {'s2': 1});
      expect(level.walk!.steps, isEmpty);
      // A lane still runs through the node, so it stays as a plain node.
      expect(level.lanes!.nodes, contains('s1'));
      expect(level.lanes!.ports, isNot(contains('s1')));

      final lampGone = edit(level, const [RemoveFitting('lamp1')]);
      expect(lampGone.toggles, isEmpty);
      expect(lampGone.scenarios, isEmpty);
      expect(lampGone.lanes!.nodes, isNot(contains('lamp1')));
    });

    test('unknown fittings are refused', () {
      expect(
        refusal(stairs(), const RemoveFitting('s9')),
        EditRefusal.unknownFitting,
      );
      expect(
        refusal(stairs(), const MoveFitting('s9', LanePoint(0, 0))),
        EditRefusal.unknownFitting,
      );
    });
  });

  group('lanes', () {
    test('a level lane stacks down, an upright one right', () {
      final level = edit(stairs(), const [
        AddLaneNode(LanePoint(0.8, 2)),
        ConnectLanes('db', 'n1', tracks: 4),
        ConnectLanes('n1', 's2', tracks: 2),
      ]);
      final edges = level.lanes!.edges;
      expect(edges[0].away, const LanePoint(0, -1));
      expect(edges[0].tracks, 4);
      expect(edges[1].away, const LanePoint(1, 0));
      expect(edges[1].tracks, 2);
    });

    test('default side for a sloping lane leans down and right', () {
      final away = LevelEditor.defaultAway(
        const LanePoint(0, 0),
        const LanePoint(1, 1),
      );
      expect(away.x, closeTo(0.7071, 1e-4));
      expect(away.y, closeTo(-0.7071, 1e-4));
    });

    test('flip, tracks and remove change only that lane', () {
      var level = edit(stairs(), const [
        ConnectLanes('db', 's1', tracks: 4),
        ConnectLanes('s1', 's2', tracks: 4),
      ]);
      final away = level.lanes!.edges[0].away;
      level = edit(level, const [
        FlipLaneSide('s1', 'db'),
        SetLaneTracks('s2', 's1', 3),
      ]);
      expect(level.lanes!.edges[0].away, away * -1);
      expect(level.lanes!.edges[1].away, const LanePoint(1, 0));
      expect(level.lanes!.edges[1].tracks, 3);
      level = edit(level, const [RemoveLane('db', 's1')]);
      expect(level.lanes!.edges.single.joins('s1', 's2'), isTrue);
    });

    test('bad lanes are refused', () {
      final level = edit(stairs(), const [ConnectLanes('db', 's1', tracks: 4)]);
      expect(
        refusal(level, const ConnectLanes('db', 'db', tracks: 4)),
        EditRefusal.sameNode,
      );
      expect(
        refusal(level, const ConnectLanes('s1', 'db', tracks: 4)),
        EditRefusal.laneExists,
      );
      expect(
        refusal(level, const ConnectLanes('db', 'zz', tracks: 4)),
        EditRefusal.unknownNode,
      );
      expect(
        refusal(level, const ConnectLanes('db', 's2', tracks: 0)),
        EditRefusal.badTracks,
      );
      expect(
        refusal(level, const SetLaneTracks('db', 's1', 0)),
        EditRefusal.badTracks,
      );
      expect(
        refusal(level, const FlipLaneSide('db', 's2')),
        EditRefusal.unknownLane,
      );
    });

    test('a node with a fitting on it cannot be removed', () {
      final level = edit(stairs(), const [
        AddLaneNode(LanePoint(1, 1)),
        ConnectLanes('n1', 'db', tracks: 2),
      ]);
      expect(refusal(level, const RemoveLaneNode('db')), EditRefusal.nodeInUse);
      final removed = edit(level, const [RemoveLaneNode('n1')]);
      expect(removed.lanes!.nodes, isNot(contains('n1')));
      expect(removed.lanes!.edges, isEmpty);
    });
  });

  group('given wires', () {
    test('need real screws and no duplicate', () {
      final wire = Wire.parse('db.P', 's1.C');
      final level = edit(stairs(), [AddGivenWire(wire)]);
      expect(level.given.given, {wire});
      expect(refusal(level, AddGivenWire(wire)), EditRefusal.wireExists);
      expect(
        refusal(level, AddGivenWire(Wire.parse('db.P', 's1.X'))),
        EditRefusal.unknownTerminal,
      );
      expect(edit(level, [RemoveGivenWire(wire)]).given.given, isEmpty);
      expect(refusal(stairs(), RemoveGivenWire(wire)), EditRefusal.noSuchItem);
    });
  });

  group('walk', () {
    test('builds a path whose stops are the steps', () {
      final level = edit(stairs(), const [
        AddWalkPoint(LanePoint(0.3, 0.2), kind: WalkKind.corridor),
        AddWalkPoint(LanePoint(1, 0.2), flip: 's1'),
        AddWalkPoint(LanePoint(1, 2.6), flip: 's2'),
      ]);
      expect(level.walk!.kind, WalkKind.corridor);
      expect(level.walk!.steps, ['s1', 's2']);
    });

    test('starts at a door and only flips switches', () {
      expect(
        refusal(stairs(), const AddWalkPoint(LanePoint(0, 0), flip: 's1')),
        EditRefusal.walkStartsAtStop,
      );
      final started = edit(stairs(), const [AddWalkPoint(LanePoint(0, 0))]);
      expect(
        refusal(started, const AddWalkPoint(LanePoint(1, 0), flip: 'lamp1')),
        EditRefusal.notASwitch,
      );
    });

    test('move, kind, remove and clear', () {
      var level = edit(stairs(), const [
        AddWalkPoint(LanePoint(0.3, 0.2)),
        AddWalkPoint(LanePoint(1, 0.2), flip: 's1'),
        AddWalkPoint(LanePoint(1, 0.2)),
        MoveWalkPoint(2, LanePoint(2, 1)),
        SetWalkKind(WalkKind.godown),
      ]);
      expect(level.walk!.path[2].at, const LanePoint(2, 1));
      expect(level.walk!.kind, WalkKind.godown);
      // Removing the door would start the walk at a switch.
      expect(
        refusal(level, const RemoveWalkPoint(0)),
        EditRefusal.walkStartsAtStop,
      );
      level = edit(level, const [RemoveWalkPoint(2)]);
      expect(level.walk!.path, hasLength(2));
      expect(edit(level, const [ClearWalk()]).walk, isNull);
      final one = edit(stairs(), const [AddWalkPoint(LanePoint(0, 0))]);
      expect(edit(one, const [RemoveWalkPoint(0)]).walk, isNull);
      expect(
        refusal(stairs(), const SetWalkKind(WalkKind.stairs)),
        EditRefusal.noWalk,
      );
      expect(refusal(level, const RemoveWalkPoint(7)), EditRefusal.noSuchItem);
    });
  });

  group('tests', () {
    test('toggles need a load and switches', () {
      expect(
        refusal(stairs(), const AddToggle('s1', ['s2'])),
        EditRefusal.notALoad,
      );
      expect(
        refusal(stairs(), const AddToggle('lamp1', ['db'])),
        EditRefusal.notASwitch,
      );
      expect(
        refusal(stairs(), const AddToggle('lamp1', [])),
        EditRefusal.notASwitch,
      );
      final level = edit(stairs(), const [
        AddToggle('lamp1', ['s2', 's1']),
      ]);
      expect(level.toggles.single.switches, ['s1', 's2']);
      expect(edit(level, const [RemoveToggle(0)]).toggles, isEmpty);
      expect(refusal(level, const RemoveToggle(1)), EditRefusal.noSuchItem);
    });

    test('cases need real positions and loads', () {
      Scenario s(Map<String, int> sw, Map<String, ExpectedLoad> ex) =>
          Scenario(switches: sw, expect: ex);
      expect(
        refusal(
          stairs(),
          AddScenario(s({'s1': 2}, {'lamp1': ExpectedLoad.on})),
        ),
        EditRefusal.badPosition,
      );
      expect(
        refusal(
          stairs(),
          AddScenario(s({'db': 0}, {'lamp1': ExpectedLoad.on})),
        ),
        EditRefusal.notASwitch,
      );
      expect(
        refusal(stairs(), AddScenario(s({'s1': 0}, {'s2': ExpectedLoad.on}))),
        EditRefusal.notALoad,
      );
      expect(
        refusal(stairs(), AddScenario(s({'s1': 0}, {}))),
        EditRefusal.emptyCase,
      );
      final level = edit(stairs(), [
        AddScenario(s({'s1': 1}, {'lamp1': ExpectedLoad.off})),
      ]);
      expect(level.scenarios, hasLength(1));
      expect(edit(level, const [RemoveScenario(0)]).scenarios, isEmpty);
    });
  });

  group('level info and scene', () {
    test('id must be a file name; empty title falls back to the id', () {
      const info = SetLevelInfo(
        id: 'c06_l05',
        title: '  ',
        par: 4,
        safety: SafetyRule.fail,
      );
      final level = edit(stairs(), const [info]);
      expect(level.id, 'c06_l05');
      expect(level.title, 'c06_l05');
      expect(level.par, 4);
      expect(level.safety, SafetyRule.fail);
      expect(
        refusal(
          level,
          const SetLevelInfo(
            id: 'Bad id',
            title: 't',
            par: 1,
            safety: SafetyRule.warn,
          ),
        ),
        EditRefusal.badId,
      );
      expect(
        refusal(
          level,
          const SetLevelInfo(
            id: 'ok',
            title: 't',
            par: -1,
            safety: SafetyRule.warn,
          ),
        ),
        EditRefusal.badPar,
      );
    });

    test('scene can be set and cleared', () {
      const scene = SceneRef(art: 'stairwell_a2', width: 3.58, height: 4.7);
      final level = edit(stairs(), const [SetScene(scene)]);
      expect(level.scene, scene);
      expect(edit(level, const [SetScene(null)]).scene, isNull);
    });
  });

  test('an edited level writes a file that reads back the same', () {
    final level = edit(stairs(), [
      const ConnectLanes('db', 's1', tracks: 4),
      AddGivenWire(Wire.parse('db.N', 'lamp1.N')),
      const AddToggle('lamp1', ['s1', 's2']),
      const AddWalkPoint(LanePoint(0.3, 0.2)),
      const AddWalkPoint(LanePoint(1, 0.2), flip: 's1'),
    ]);
    final json = level.toJson();
    expect(Level.fromJson(json).toJson(), json);
  });
}
