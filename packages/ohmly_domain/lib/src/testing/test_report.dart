import '../model/scenario.dart';
import '../sim/sim_result.dart';

/// The outcome of one scenario.
final class CaseResult {
  const CaseResult({
    required this.scenario,
    required this.result,
    required this.wrongLoads,
    required this.unsafe,
  });

  final Scenario scenario;
  final SimResult result;

  /// Loads whose state did not match the expectation, sorted.
  final List<String> wrongLoads;

  /// A safety warning on a level whose rule is [SafetyRule.fail].
  final bool unsafe;

  bool get passed => wrongLoads.isEmpty && !unsafe && !result.mcbTripped;
}

/// Every case of a Walk · Test run, in level order.
final class TestReport {
  const TestReport(this.cases);

  final List<CaseResult> cases;

  bool get passed => cases.isNotEmpty && cases.every((c) => c.passed);
  int get passedCount => cases.where((c) => c.passed).length;
}
