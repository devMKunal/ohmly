import '../sim/sim_result.dart';

/// What a level expects a load to do in one test case.
enum ExpectedLoad {
  /// Any glow counts (dim or bright).
  on,
  off,
  dim,
  bright;

  /// Parses level-file values: `on`, `off`, `dim`, `bright`.
  static ExpectedLoad parse(String value) => values.firstWhere(
    (e) => e.name == value,
    orElse: () =>
        throw FormatException('Expected on, off, dim or bright', value),
  );

  bool matches(LoadState actual) => switch (this) {
    on => actual != LoadState.off,
    off => actual == LoadState.off,
    dim => actual == LoadState.dim,
    bright => actual == LoadState.bright,
  };
}

/// One test case: switch positions and the load states they must give.
final class Scenario {
  const Scenario({required this.switches, required this.expect});

  final Map<String, int> switches;
  final Map<String, ExpectedLoad> expect;

  @override
  String toString() => 'Scenario($switches -> $expect)';
}

/// How a level treats a switch on the neutral (design doc: fail on the
/// chapters that teach it, warn elsewhere).
enum SafetyRule {
  warn,
  fail;

  static SafetyRule parse(String value) => values.firstWhere(
    (e) => e.name == value,
    orElse: () => throw FormatException('Expected warn or fail', value),
  );
}

/// A rule for multi-way switching: flipping any one of [switches] must
/// toggle [load] between off and on, from every position.
///
/// It does not fix which positions mean "on", so both correct ways of
/// wiring staircase travellers pass. The runner walks every position of
/// [switches] in Gray-code order (one flip per step).
final class ToggleCheck {
  ToggleCheck({required this.load, required Iterable<String> switches})
    : switches = List.unmodifiable(switches.toList()..sort()) {
    if (this.switches.isEmpty) {
      throw ArgumentError.value(switches, 'switches', 'Needs a switch');
    }
  }

  final String load;
  final List<String> switches;

  @override
  String toString() => 'ToggleCheck($load by $switches)';
}
