import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/room.dart';

/// A room as stored in level JSON (schema v2 subset). Parsing and mapping
/// live here so the domain never sees JSON.
class RoomModel {
  const RoomModel({
    required this.id,
    required this.title,
    required this.fittings,
    required this.given,
    required this.scenarios,
    required this.toggles,
    required this.switchOnPhase,
    required this.par,
    this.lanes,
  });

  /// Throws [ContentException] on any malformed field.
  factory RoomModel.fromJson(Map<String, Object?> json) {
    try {
      final fittings = (json['fittings']! as List<Object?>)
          .cast<Map<String, Object?>>();
      final given = ((json['given'] as List<Object?>?) ?? const [])
          .cast<List<Object?>>();
      final scenarios = ((json['scenarios'] as List<Object?>?) ?? const [])
          .cast<Map<String, Object?>>();
      final toggles = ((json['toggles'] as List<Object?>?) ?? const [])
          .cast<Map<String, Object?>>();
      final rules = (json['rules'] as Map<String, Object?>?) ?? const {};
      return RoomModel(
        id: json['id']! as String,
        title: (json['title'] as String?) ?? json['id']! as String,
        fittings: [
          for (final f in fittings)
            (
              id: f['id']! as String,
              kind: f['kind']! as String,
              at: f['at']! as String,
            ),
        ],
        given: [for (final p in given) (p[0]! as String, p[1]! as String)],
        scenarios: [
          for (final sc in scenarios)
            (
              switches: (sc['switches']! as Map<String, Object?>).map(
                (k, v) => MapEntry(k, v! as int),
              ),
              expect: (sc['expect']! as Map<String, Object?>).map(
                (k, v) => MapEntry(k, v! as String),
              ),
            ),
        ],
        toggles: [
          for (final t in toggles)
            (
              load: t['load']! as String,
              switches: (t['switches']! as List<Object?>).cast<String>(),
            ),
        ],
        switchOnPhase: (rules['switchOnPhase'] as String?) ?? 'warn',
        par: (json['par'] as int?) ?? 0,
        lanes: switch (json['lanes']) {
          null => null,
          final Map<String, Object?> l => _lanes(l),
          _ => throw const FormatException('lanes must be an object'),
        },
      );
    } on Object catch (e) {
      throw ContentException('Bad room ${json['id']}: $e');
    }
  }

  final String id;

  /// Shown in lists. Level files will hold an l10n key here.
  final String title;
  final List<({String id, String kind, String at})> fittings;
  final List<(String, String)> given;
  final List<({Map<String, int> switches, Map<String, String> expect})>
  scenarios;

  /// Level file `toggles`: `{load, switches}` for multi-way switching.
  final List<({String load, List<String> switches})> toggles;

  /// `warn` or `fail` (level file `rules.switchOnPhase`).
  final String switchOnPhase;
  final int par;

  /// Level file `lanes`: nodes `{id: [x, y]}`, edges
  /// `[a, b, tracks, awayX, awayY]`, ports `{anchor: node}`. Null when the
  /// room has no lane map yet.
  final LaneMap? lanes;

  static LaneMap _lanes(Map<String, Object?> json) {
    double n(Object? v) => (v! as num).toDouble();
    final nodes = (json['nodes']! as Map<String, Object?>).map((id, xy) {
      final p = xy! as List<Object?>;
      return MapEntry(id, LanePoint(n(p[0]), n(p[1])));
    });
    final edges = [
      for (final e in (json['edges']! as List<Object?>).cast<List<Object?>>())
        LaneEdge(
          e[0]! as String,
          e[1]! as String,
          tracks: e[2]! as int,
          away: LanePoint(n(e[3]), n(e[4])),
        ),
    ];
    final ports = (json['ports']! as Map<String, Object?>).map(
      (k, v) => MapEntry(k, v! as String),
    );
    return LaneMap(nodes: nodes, edges: edges, ports: ports);
  }

  /// Throws [ContentException] for unknown fitting kinds or terminals.
  Room toEntity() {
    try {
      return Room(
        id: id,
        title: title,
        fittings: [
          for (final f in fittings)
            Fitting(id: f.id, kind: FittingKinds.of(f.kind), anchor: f.at),
        ],
        wiring: Wiring(given: [for (final (a, b) in given) Wire.parse(a, b)]),
        scenarios: [
          for (final sc in scenarios)
            Scenario(
              switches: sc.switches,
              expect: sc.expect.map(
                (k, v) => MapEntry(k, ExpectedLoad.parse(v)),
              ),
            ),
        ],
        toggles: [
          for (final t in toggles)
            ToggleCheck(load: t.load, switches: t.switches),
        ],
        safety: SafetyRule.parse(switchOnPhase),
        par: par,
        lanes: lanes,
      );
    } on ArgumentError catch (e) {
      throw ContentException('Bad room $id: ${e.message}');
    } on FormatException catch (e) {
      throw ContentException('Bad room $id: ${e.message}');
    }
  }
}
