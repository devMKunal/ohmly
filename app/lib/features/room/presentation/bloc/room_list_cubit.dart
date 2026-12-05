import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../progress/domain/entities/level_progress.dart';
import '../../../progress/domain/usecases/load_all_progress.dart';
import '../../domain/repositories/room_repository.dart';
import 'room_list_state.dart';

/// The plain list of rooms (the design's All levels side door), with the
/// bulbs saved for each.
class RoomListCubit extends Cubit<RoomListState> {
  RoomListCubit({required this._repository, required this._loadProgress})
    : super(const RoomListLoading());

  final RoomRepository _repository;
  final LoadAllProgress _loadProgress;

  /// Also called on return from a room, so new bulbs show at once.
  Future<void> load() async {
    final rooms = await _repository.loadAll();
    // Unreadable progress must not hide the levels: show them unlit. The
    // repository has already reported anything unexpected.
    final progress = (await _loadProgress()).when(
      ok: (p) => p,
      err: (_) => const <String, LevelProgress>{},
    );
    emit(
      rooms.when(
        ok: (r) => RoomListReady(r, progress: progress),
        err: RoomListFailed.new,
      ),
    );
  }
}
