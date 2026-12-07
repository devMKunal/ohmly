import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/load_town.dart';
import 'street_state.dart';

/// One chapter's street of homes.
class StreetCubit extends Cubit<StreetState> {
  StreetCubit(this._loadTown) : super(const StreetLoading());

  final LoadTown _loadTown;

  /// Loads [chapter]'s street. [arriving] names a level whose bulbs fly
  /// into its home; a reload (on return from a room) passes none.
  Future<void> load(int chapter, {String? arriving}) async {
    final town = await _loadTown();
    emit(
      town.when(
        ok: (t) => StreetReady(t.area(chapter), arriving: arriving),
        err: StreetFailed.new,
      ),
    );
  }

  /// The bulbs have landed; a rebuild must not fly them again.
  void arrivalShown() {
    if (state case StreetReady(:final area, arriving: _?)) {
      emit(StreetReady(area));
    }
  }
}
