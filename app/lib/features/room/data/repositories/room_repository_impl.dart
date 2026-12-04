import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/room.dart';
import '../../domain/repositories/room_repository.dart';
import '../datasources/room_data_source.dart';

class RoomRepositoryImpl implements RoomRepository {
  const RoomRepositoryImpl(this._source, this._reporter);

  final RoomDataSource _source;
  final ErrorReporter _reporter;

  @override
  Future<Result<List<Room>>> loadAll() => guard(
    () async => [for (final m in await _source.readAll()) m.toEntity()],
    reporter: _reporter,
  );

  @override
  Future<Result<Room>> load(String roomId) => guard(
    () async => (await _source.read(roomId)).toEntity(),
    reporter: _reporter,
  );
}
