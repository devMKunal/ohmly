import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../progress/domain/entities/level_progress.dart';
import '../../../progress/domain/usecases/load_all_progress.dart';
import '../../../town/domain/usecases/load_town.dart';
import '../../domain/repositories/room_repository.dart';
import 'room_list_state.dart';

/// The plain list of rooms (the design's All levels side door), with the
/// bulbs saved for each and which are locked behind their chapter.
class RoomListCubit extends Cubit<RoomListState> {
  RoomListCubit({
    required this._repository,
    required this._loadProgress,
    required this._loadTown,
  }) : super(const RoomListLoading());

  final RoomRepository _repository;
  final LoadAllProgress _loadProgress;
  final LoadTown _loadTown;

  /// Also called on return from a room, so new bulbs show at once.
  Future<void> load() async {
    final rooms = await _repository.loadAll();
    // Unreadable progress must not hide the levels: show them unlit. The
    // repository has already reported anything unexpected.
    final progress = (await _loadProgress()).when(
      ok: (p) => p,
      err: (_) => const <String, LevelProgress>{},
    );
    // Likewise an unreadable town locks nothing.
    final town = (await _loadTown()).when(ok: (t) => t, err: (_) => null);
    emit(
      rooms.when(
        ok: (r) => RoomListReady(
          r,
          progress: progress,
          locked: {
            if (town != null)
              for (final room in r)
                if (town.contains(room.id) && !town.canPlay(room.id)) room.id,
          },
        ),
        err: RoomListFailed.new,
      ),
    );
  }
}
