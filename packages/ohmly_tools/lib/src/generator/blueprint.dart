import 'package:ohmly_domain/ohmly_domain.dart';

/// A painted room the generator can wire: where its DB sits, the height of
/// its ceiling run and its switches, and the named spots where ceiling
/// fittings (lamps, junction boxes) and wall switches may go. Spots come
/// from the art (clear of doors, windows and furniture), so any pick looks
/// right. Positions are in metres, origin bottom-left, as in level files.
final class SceneKit {
  SceneKit({
    required this.art,
    required this.width,
    required this.height,
    required this.db,
    required this.runY,
    required this.switchY,
    required Map<String, double> ceiling,
    required Map<String, double> wall,
    this.tracks = 8,
  }) : ceiling = Map.unmodifiable(ceiling),
       wall = Map.unmodifiable(wall) {
    final clash = ceiling.keys.toSet().intersection(wall.keys.toSet());
    if (clash.isNotEmpty) {
      throw FormatException('Scene $art names spots twice: $clash');
    }
  }

  /// `{size: [w, h], db: [x, y], runY, switchY, ceiling: {spot: x},
  /// wall: {spot: x}, tracks?}`.
  factory SceneKit.fromJson(String art, Map<String, Object?> json) {
    final size = _numbers(json['size']);
    final db = _numbers(json['db']);
    return SceneKit(
      art: art,
      width: size[0],
      height: size[1],
      db: LanePoint(db[0], db[1]),
      runY: _number(json['runY']),
      switchY: _number(json['switchY']),
      ceiling: _spots(json['ceiling']),
      wall: _spots(json['wall']),
      tracks: (json['tracks'] as int?) ?? 8,
    );
  }

  /// The anchor every generated DB sits on.
  static const dbAnchor = 'db_wall';

  final String art;
  final double width;
  final double height;
  final LanePoint db;

  /// The ceiling run every wire travels along (lamp roses sit on it).
  final double runY;

  /// Switch plates' height (1.25 m above the floor in the home scenes).
  final double switchY;

  /// Ceiling spots (lamps, junction boxes): name to x.
  final Map<String, double> ceiling;

  /// Wall spots (switches): name to x.
  final Map<String, double> wall;
  final int tracks;

  SceneRef get scene => SceneRef(art: art, width: width, height: height);

  bool hasSpot(String name) =>
      ceiling.containsKey(name) || wall.containsKey(name);
}

/// What a load does in every case: always on (wired straight to the DB,
/// as in chapter 1), always off (a broken holder), or follows a switch.
sealed class LoadControl {
  const LoadControl();

  /// `always`, `off`, or a switch id.
  static LoadControl parse(String value) => switch (value) {
    'always' => const AlwaysOn(),
    'off' => const KeptOff(),
    final id => FollowsSwitch(id),
  };
}

final class AlwaysOn extends LoadControl {
  const AlwaysOn();
}

final class KeptOff extends LoadControl {
  const KeptOff();
}

/// Bright when switch [switchId] is on (state 1), off otherwise.
final class FollowsSwitch extends LoadControl {
  const FollowsSwitch(this.switchId);

  final String switchId;
}

/// Which wires the room starts with.
enum GivenPlan {
  /// A bare wall: the player places every wire.
  none,

  /// The neutral run is in place (big rooms whose lesson is switching).
  neutral,

  /// Pre-wired with one wire missing on the switched side (fault level):
  /// par 1.
  fault;

  static GivenPlan parse(String value) => values.firstWhere(
    (v) => v.name == value,
    orElse: () =>
        throw FormatException('Expected none, neutral or fault', value),
  );
}

/// One fitting in a recipe: its kind and name, and the spots it may take
/// (the generator picks one). The DB needs no spots.
final class FittingPlan {
  FittingPlan({
    required this.id,
    required this.kind,
    required this.name,
    List<String> spots = const [],
  }) : spots = List.unmodifiable(spots);

  final String id;
  final FittingKind kind;
  final String name;
  final List<String> spots;
}

/// One level to generate: the story (title, brief, names) is written by a
/// person; the generator picks the spots, writes the cases from [control],
/// solves par and lays the lanes.
final class LevelRecipe {
  LevelRecipe({
    required this.id,
    required this.title,
    required this.brief,
    required this.scene,
    required List<FittingPlan> fittings,
    required Map<String, LoadControl> control,
    this.given = GivenPlan.none,
    this.targetPar,
  }) : fittings = List.unmodifiable(fittings),
       control = Map.unmodifiable(control) {
    final ids = {for (final f in fittings) f.id};
    if (ids.length != fittings.length) {
      throw FormatException('Recipe $id names a fitting twice');
    }
    if (!fittings.any((f) => f.kind.isSupply)) {
      throw FormatException('Recipe $id has no DB');
    }
    for (final f in fittings) {
      if (f.kind.load != null && !control.containsKey(f.id)) {
        throw FormatException('Recipe $id: say what ${f.id} does in control');
      }
      if (!f.kind.isSupply && f.spots.isEmpty) {
        throw FormatException('Recipe $id: ${f.id} needs at least one spot');
      }
    }
    for (final MapEntry(key: load, value: c) in control.entries) {
      final f = fittings.where((f) => f.id == load).firstOrNull;
      if (f == null || f.kind.load == null) {
        throw FormatException('Recipe $id: control names $load, not a load');
      }
      if (c case FollowsSwitch(:final switchId)
          when !fittings.any((f) => f.id == switchId && f.kind.isSwitch)) {
        throw FormatException('Recipe $id: $load follows $switchId, no switch');
      }
    }
  }

  /// `{id, title, brief, scene, fittings: [{id, kind, name, at: [spot]}],
  /// control: {load: "always" | "off" | switchId}, given?, targetPar?}`.
  factory LevelRecipe.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! String) throw const FormatException('Recipe needs an id');
    try {
      return LevelRecipe(
        id: id,
        title: json['title']! as String,
        brief: json['brief']! as String,
        scene: json['scene']! as String,
        fittings: [
          for (final f
              in (json['fittings']! as List<Object?>)
                  .cast<Map<String, Object?>>())
            FittingPlan(
              id: f['id']! as String,
              kind: FittingKinds.of(f['kind']! as String),
              name: f['name']! as String,
              spots: ((f['at'] as List<Object?>?) ?? const []).cast<String>(),
            ),
        ],
        control: (json['control']! as Map<String, Object?>).map(
          (k, v) => MapEntry(k, LoadControl.parse(v! as String)),
        ),
        given: GivenPlan.parse((json['given'] as String?) ?? 'none'),
        targetPar: json['targetPar'] as int?,
      );
    } on TypeError catch (e) {
      throw FormatException('Recipe $id: bad field ($e)');
    } on ArgumentError catch (e) {
      throw FormatException('Recipe $id: ${e.message}');
    }
  }

  final String id;
  final String title;
  final String brief;
  final String scene;
  final List<FittingPlan> fittings;
  final Map<String, LoadControl> control;
  final GivenPlan given;

  /// The par the author has in mind; candidates nearer it rank higher.
  final int? targetPar;
}

/// A chapter's generator input (`tool/blueprints/cNN.json`): its scenes,
/// its safety rule and one recipe per level.
final class ChapterBlueprint {
  ChapterBlueprint({
    required this.safety,
    required Map<String, SceneKit> scenes,
    required List<LevelRecipe> levels,
  }) : scenes = Map.unmodifiable(scenes),
       levels = List.unmodifiable(levels) {
    for (final r in levels) {
      final kit = scenes[r.scene];
      if (kit == null) {
        throw FormatException('Recipe ${r.id}: unknown scene ${r.scene}');
      }
      for (final f in r.fittings) {
        for (final s in f.spots) {
          final ok = f.kind.isSwitch
              ? kit.wall.containsKey(s)
              : kit.ceiling.containsKey(s);
          if (!ok) {
            throw FormatException(
              'Recipe ${r.id}: ${f.id} cannot sit on ${r.scene} spot $s',
            );
          }
        }
      }
    }
  }

  /// `{rules: {switchOnPhase}, scenes: {art: SceneKit}, levels: [recipe]}`.
  factory ChapterBlueprint.fromJson(Map<String, Object?> json) {
    final rules = (json['rules'] as Map<String, Object?>?) ?? const {};
    return ChapterBlueprint(
      safety: SafetyRule.parse(
        (rules['switchOnPhase'] as String?) ?? SafetyRule.warn.name,
      ),
      scenes: {
        for (final MapEntry(:key, :value)
            in (json['scenes']! as Map<String, Object?>).entries)
          key: SceneKit.fromJson(key, value! as Map<String, Object?>),
      },
      levels: [
        for (final l
            in (json['levels']! as List<Object?>).cast<Map<String, Object?>>())
          LevelRecipe.fromJson(l),
      ],
    );
  }

  final SafetyRule safety;
  final Map<String, SceneKit> scenes;
  final List<LevelRecipe> levels;
}

double _number(Object? v) => switch (v) {
  final num n => n.toDouble(),
  _ => throw FormatException('Expected a number', '$v'),
};

List<double> _numbers(Object? v) => switch (v) {
  final List<Object?> l when l.length == 2 => [_number(l[0]), _number(l[1])],
  _ => throw FormatException('Expected [x, y]', '$v'),
};

Map<String, double> _spots(Object? v) => switch (v) {
  final Map<String, Object?> m => m.map((k, x) => MapEntry(k, _number(x))),
  null => const {},
  _ => throw FormatException('Expected {spot: x}', '$v'),
};
