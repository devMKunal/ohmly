import 'package:ohmly/core/error/error_reporter.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/core/id/id_generator.dart';
import 'package:ohmly/core/time/clock.dart';
import 'package:ohmly/features/progress/data/datasources/draft_local_data_source.dart';
import 'package:ohmly/features/progress/data/datasources/progress_local_data_source.dart';
import 'package:ohmly/features/progress/data/models/level_progress_model.dart';
import 'package:ohmly/features/room/data/datasources/demo_room_data_source.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// Records reported errors instead of printing them.
class RecordingErrorReporter implements ErrorReporter {
  final errors = <Object>[];

  @override
  void report(Object error, StackTrace? stack, {bool fatal = false}) =>
      errors.add(error);
}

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
  final drafts = <String, List<Wire>>{};

  @override
  Future<List<Wire>> read(String levelId) async => drafts[levelId] ?? const [];

  @override
  Future<void> write(String levelId, List<Wire> wires, DateTime at) async {
    if (wires.isEmpty) {
      drafts.remove(levelId);
    } else {
      drafts[levelId] = List.unmodifiable(wires);
    }
  }
}
