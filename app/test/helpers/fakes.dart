import 'dart:convert';
import 'dart:io';

import 'package:ohmly/core/content/level_place.dart';
import 'package:ohmly/core/error/error_reporter.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/core/id/id_generator.dart';
import 'package:ohmly/core/time/clock.dart';
import 'package:ohmly/features/hints/data/datasources/hint_wallet_local_data_source.dart';
import 'package:ohmly/features/hints/data/models/hint_wallet_model.dart';
import 'package:ohmly/features/progress/data/datasources/draft_local_data_source.dart';
import 'package:ohmly/features/progress/domain/entities/wiring_draft.dart';
import 'package:ohmly/features/progress/data/datasources/progress_local_data_source.dart';
import 'package:ohmly/features/progress/data/models/level_progress_model.dart';
import 'package:ohmly/features/room/data/datasources/demo_room_data_source.dart';
import 'package:ohmly/features/room/data/models/room_model.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/town/domain/entities/level_entry.dart';
import 'package:ohmly/features/town/domain/repositories/level_catalog_repository.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// Records reported errors instead of printing them.
class RecordingErrorReporter implements ErrorReporter {
  final errors = <Object>[];

  @override
  void report(Object error, StackTrace? stack, {bool fatal = false}) =>
      errors.add(error);
}

/// A staircase with a three-stop walk (up, back down, up again would be
/// four; three keep tests short): s1 at the foot, s2 at the top, s1 again.
/// [placed] wires it; crossed travellers pass.
Room stairRoom({List<Wire>? placed}) => Room(
  id: 'stairs',
  title: 'Stairs',
  fittings: [
    Fitting(id: 'db', kind: FittingKinds.db, anchor: 'db'),
    Fitting(id: 's1', kind: FittingKinds.switch2, anchor: 's1'),
    Fitting(id: 's2', kind: FittingKinds.switch2, anchor: 's2'),
    Fitting(id: 'lamp1', kind: FittingKinds.lamp, anchor: 'lamp'),
  ],
  wiring: Wiring(placed: placed ?? stairsCrossed),
  toggles: [
    ToggleCheck(load: 'lamp1', switches: ['s1', 's2']),
  ],
  safety: SafetyRule.fail,
  par: 5,
  walk: Walk(
    kind: WalkKind.stairs,
    path: const [
      WalkPoint(LanePoint(0.3, 0.2)),
      WalkPoint(LanePoint(1, 0.2), flip: 's1'),
      WalkPoint(LanePoint(1, 2.6), flip: 's2'),
      WalkPoint(LanePoint(1, 0.2), flip: 's1'),
      WalkPoint(LanePoint(1, 2.6), flip: 's2'),
    ],
  ),
);

/// Correct staircase wiring with crossed travellers: the lamp starts off.
final stairsCrossed = [
  Wire.parse('db.P', 's1.C'),
  Wire.parse('s1.L1', 's2.L2'),
  Wire.parse('s1.L2', 's2.L1'),
  Wire.parse('s2.C', 'lamp1.L'),
  Wire.parse('lamp1.N', 'db.N'),
];

/// One traveller only: passes a single trip up, fails the second.
final stairsOneTraveller = [
  Wire.parse('db.P', 's1.C'),
  Wire.parse('s1.L2', 's2.L1'),
  Wire.parse('s2.C', 'lamp1.L'),
  Wire.parse('lamp1.N', 'db.N'),
];

/// s1.L2 back to N: flipping s1 shorts phase to neutral.
final stairsShort = [
  Wire.parse('db.P', 's1.C'),
  Wire.parse('s1.L1', 's2.L2'),
  Wire.parse('s1.L2', 'db.N'),
  Wire.parse('s2.C', 'lamp1.L'),
  Wire.parse('lamp1.N', 'db.N'),
];

/// The painted staircase level (c06_l04) from the app's level file, wired
/// with [placed]. Widget tests run from the app folder.
Room paintedStairs({List<Wire> placed = const []}) => RoomModel.fromJson(
  jsonDecode(File('assets/levels/c06_l04.json').readAsStringSync())
      as Map<String, Object?>,
).toEntity().copyWith(wiring: Wiring(placed: placed));

/// The demo room as an entity, for use-case and bloc tests.
Future<Room> demoRoom() async =>
    (await const DemoRoomDataSource().read('demo_one_lamp')).toEntity();

T okValue<T>(Result<T> r) =>
    r.when(ok: (v) => v, err: (f) => throw StateError('expected Ok, got $f'));

/// Progress kept in a map, honouring the [ProgressLocalDataSource] contract.
class InMemoryProgressSource implements ProgressLocalDataSource {
  InMemoryProgressSource({this.id = 'player-1'});

  final String id;
  final rows = <String, LevelProgressModel>{};

  @override
  Future<LevelProgressModel?> read(String levelId) async => rows[levelId];

  @override
  Future<List<LevelProgressModel>> readAll() async => rows.values.toList();

  @override
  Future<void> write(LevelProgressModel progress) async =>
      rows[progress.levelId] = progress;

  @override
  Future<String> playerId() async => id;
}

/// A clock stuck at [time].
class FixedClock implements Clock {
  FixedClock(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

/// Hands out `id-1`, `id-2`, ...
class CountingIdGenerator implements IdGenerator {
  var _n = 0;

  @override
  String newId() => 'id-${++_n}';
}

/// Drafts kept in a map, honouring the [DraftLocalDataSource] contract.
class InMemoryDraftSource implements DraftLocalDataSource {
  final drafts = <String, WiringDraft>{};

  @override
  Future<WiringDraft> read(String levelId) async =>
      drafts[levelId] ?? WiringDraft.empty;

  @override
  Future<void> write(String levelId, WiringDraft draft, DateTime at) async {
    if (draft.isEmpty) {
      drafts.remove(levelId);
    } else {
      drafts[levelId] = draft;
    }
  }
}

/// The hint wallet in memory, honouring the [HintWalletLocalDataSource]
/// contract.
class InMemoryHintWalletSource implements HintWalletLocalDataSource {
  HintWalletModel? saved;

  @override
  Future<HintWalletModel?> read() async => saved;

  @override
  Future<void> write(HintWalletModel wallet) async => saved = wallet;
}

/// A town level entry for [id] (like `c01_l02`), titled by its id.
LevelEntry levelEntry(String id, {String? title}) =>
    LevelEntry(id: id, title: title ?? id, place: LevelPlace.of(id)!);

/// Saved progress for [levelId] with [bulbs] (all 3 by default).
LevelProgress progressFor(
  String levelId, {
  Bulbs bulbs = const Bulbs(solved: true, withinPar: true, noHints: true),
}) => LevelProgress(
  levelId: levelId,
  bulbs: bulbs,
  bestWires: 3,
  updatedAt: DateTime.utc(2026, 12, 7),
);

/// The level list from memory; set [failure] to make it fail.
class FakeLevelCatalog implements LevelCatalogRepository {
  FakeLevelCatalog(this.levels);

  final List<LevelEntry> levels;
  Failure? failure;

  @override
  Future<Result<List<LevelEntry>>> loadAll() async =>
      failure == null ? Ok(levels) : Err(failure!);
}
