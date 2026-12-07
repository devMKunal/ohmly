import 'dart:isolate';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import 'hint_data_source.dart';

/// Searches on a background isolate: the stored solution answers at once,
/// but when the player took another road the solver may need a moment, and
/// the room must keep drawing meanwhile.
class IsolateHintDataSource implements HintDataSource {
  const IsolateHintDataSource(this._finder);

  final HintFinder _finder;

  @override
  Future<HintOutcome> find(Level level, Wiring wiring) {
    final finder = _finder;
    return Isolate.run(() => finder.find(level, wiring));
  }
}
