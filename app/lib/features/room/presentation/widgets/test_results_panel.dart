import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// One row per Walk · Test case: switch positions and pass or fail.
/// Pass and fail differ by icon and word, never by colour alone.
class TestResultsPanel extends StatelessWidget {
  const TestResultsPanel({super.key, required this.report});

  final TestReport report;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in report.cases)
          ListTile(
            dense: true,
            minTileHeight: AppSizes.minTapTarget,
            leading: Icon(
              c.passed ? Icons.check_circle : Icons.cancel,
              color: c.passed ? OhmlyColors.pass : OhmlyColors.fail,
            ),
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
