import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import 'result_badge.dart';

/// One row per Walk · Test case: switch positions and pass or fail.
/// Pass and fail differ by mark shape and word, never by colour alone.
/// Tapping a failed case replays it slowly.
class TestResultsPanel extends StatelessWidget {
  const TestResultsPanel({super.key, required this.report, this.onReplay});

  final TestReport report;
  final ValueChanged<int>? onReplay;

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
            title: Text(_describe(c.scenario)),
            trailing: Text(
              c.passed ? AppStrings.casePassed : AppStrings.caseFailed,
            ),
          ),
      ],
    );
  }

  static String _describe(Scenario s) {
    if (s.switches.isEmpty) return '—';
    final ids = s.switches.keys.toList()..sort();
    return ids
        .map(
          (id) => '$id ${s.switches[id] == 0 ? AppStrings.off : AppStrings.on}',
        )
        .join(', ');
  }
}
