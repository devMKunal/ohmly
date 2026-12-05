import 'package:ohmly_domain/ohmly_domain.dart';

/// Runs a level's Walk · Test on a wiring, as the game does.
final class LevelWalkTest {
  const LevelWalkTest([this._runner = const ScenarioRunner()]);

  final ScenarioRunner _runner;

  TestReport run(Level level, Wiring wiring) => _runner.run(
    fittings: level.fittings,
    wiring: wiring,
    scenarios: level.scenarios,
    toggles: level.toggles,
    safety: level.safety,
  );

  bool passes(Level level, Wiring wiring) => run(level, wiring).passed;
}
