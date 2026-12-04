import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/room_repository.dart';
import 'room_list_state.dart';

/// The plain list of rooms (the design's All levels side door).
class RoomListCubit extends Cubit<RoomListState> {
  RoomListCubit({required this._repository}) : super(const RoomListLoading());

  final RoomRepository _repository;

  Future<void> load() async {
    final result = await _repository.loadAll();
    emit(result.when(ok: RoomListReady.new, err: RoomListFailed.new));
  }
}
