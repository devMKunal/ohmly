import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/fitting_names.dart';

/// How a Walk · Test case reads on screen, shared by the goal list (before
/// a test) and the results list (after one).
abstract final class CaseWords {
  /// Switch positions, sorted by id (`Hall switch ON`), or '' when there are none.
  static String switches(Scenario s, FittingNames names) {
    final ids = s.switches.keys.toList()..sort();
    return ids
        .map(
          (id) =>
              '${names(id)} ${s.switches[id] == 0 ? AppStrings.off : AppStrings.on}',
        )
        .join(', ');
  }

  /// What every load must do, sorted (`lamp1 bright, lamp2 off`).
  static String expected(Scenario s, FittingNames names) {
    final ids = s.expect.keys.toList()..sort();
    return ids
        .map((id) => '${names(id)} ${AppStrings.expectWord(s.expect[id]!)}')
        .join(', ');
  }

  /// The whole goal of one case: `s1 ON: lamp1 on`, or just the loads in a
  /// room with no switch.
  static String goal(Scenario s, FittingNames names) => s.switches.isEmpty
      ? expected(s, names)
      : AppStrings.caseGoal(switches(s, names), expected(s, names));

  /// Which loads were wrong in a failed case, and how.
  static String wrong(CaseResult c, FittingNames names) => c.wrongLoads
      .map(
        (id) => AppStrings.loadWas(
          names(id),
          AppStrings.loadWord(c.result.loads[id] ?? LoadState.off),
          AppStrings.expectWord(c.scenario.expect[id]!),
        ),
      )
      .join('; ');
}
