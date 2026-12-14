import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/load_town.dart';
import 'town_state.dart';

/// The town map: which chapters are open and how lit each area is.
class TownCubit extends Cubit<TownState> {
  TownCubit(this._loadTown) : super(const TownLoading());

  final LoadTown _loadTown;

  /// Also called on return from a street or room, so new bulbs show.
  Future<void> load() async {
    final town = await _loadTown();
    // The town page can be replaced while it loads (a finale's reveal
    // opens a new one).
    if (isClosed) return;
    emit(town.when(ok: TownReady.new, err: TownFailed.new));
  }
}
