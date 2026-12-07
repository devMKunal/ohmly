import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/room.dart';
import '../../domain/repositories/hint_repository.dart';
import '../datasources/hint_data_source.dart';

class HintRepositoryImpl implements HintRepository {
  const HintRepositoryImpl(this._source, this._reporter);

  final HintDataSource _source;
  final ErrorReporter _reporter;

  @override
  Future<Result<HintOutcome>> find(Room room) => guard(
    () => _source.find(_levelOf(room), room.wiring),
    reporter: _reporter,
  );

  /// The level the room was made from, as the hint search reads it.
  static Level _levelOf(Room room) => Level(
    id: room.id,
    title: room.title,
    fittings: room.fittings,
    given: Wiring(given: room.wiring.given),
    scenarios: room.scenarios,
    toggles: room.toggles,
    safety: room.safety,
    par: room.par,
    solution: room.solution,
    lanes: room.lanes,
    scene: room.scene,
    walk: room.walk,
  );
}
