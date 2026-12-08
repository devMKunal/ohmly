import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/fitting_names.dart';
import 'case_words.dart';
import 'result_badge.dart';

/// One row per Walk · Test case: switch positions (or, in a room with no
/// switch, what each lamp must do) and pass or fail. A failed row says
/// which lamp was wrong and how, so a dim lamp is told apart from a bright
/// one. Pass and fail differ by mark shape and word, never by colour
/// alone. Tapping a failed case replays it slowly.
class TestResultsPanel extends StatelessWidget {
  const TestResultsPanel({
    super.key,
    required this.report,
    this.onReplay,
    this.names = FittingNames.none,
  });

  final TestReport report;
  final ValueChanged<int>? onReplay;
  final FittingNames names;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, c) in report.cases.indexed)
          ListTile(
            key: ValueKey('case-row-$i'),
            dense: true,
            minTileHeight: AppSizes.minTapTarget,
            onTap: c.passed || onReplay == null ? null : () => onReplay!(i),
            leading: ResultBadge(passed: c.passed),
            title: Text(
              c.scenario.switches.isEmpty
                  ? CaseWords.expected(c.scenario, names)
                  : CaseWords.switches(c.scenario, names),
            ),
            subtitle: c.passed || c.wrongLoads.isEmpty
                ? null
                : Text(CaseWords.wrong(c, names)),
            trailing: Text(
              c.passed ? AppStrings.casePassed : AppStrings.caseFailed,
            ),
          ),
      ],
    );
  }
}
