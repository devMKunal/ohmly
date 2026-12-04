import 'package:ohmly/core/error/error_reporter.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/room/data/datasources/demo_room_data_source.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';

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
