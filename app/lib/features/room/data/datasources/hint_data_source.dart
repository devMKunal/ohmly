import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

/// Runs the hint search on a level and its current wiring.
abstract interface class HintDataSource {
  Future<HintOutcome> find(Level level, Wiring wiring);
}
