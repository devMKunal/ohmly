import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/fitting_names.dart';
import 'case_words.dart';
import 'result_badge.dart';

/// What the room must do, shown before Walk · Test: the level's one-line
/// brief, then one row per case (and per multi-way switching rule), each
/// with an empty ring that Walk · Test turns into pass or fail.
class GoalPanel extends StatelessWidget {
  const GoalPanel({
    super.key,
    this.brief,
    required this.scenarios,
    this.toggles = const [],
    this.names = FittingNames.none,
  });

  final String? brief;
  final List<Scenario> scenarios;
  final List<ToggleCheck> toggles;
  final FittingNames names;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppStrings.goal, style: text.titleSmall),
        if (brief case final b?)
          Text(b, key: const ValueKey('goal-brief'), style: text.bodyMedium),
        for (final (i, s) in scenarios.indexed)
          ListTile(
            key: ValueKey('goal-row-$i'),
            dense: true,
            minTileHeight: AppSizes.minTapTarget,
            leading: const ResultBadge(passed: null),
            title: Text(CaseWords.goal(s, names)),
          ),
        for (final (i, t) in toggles.indexed)
          ListTile(
            key: ValueKey('goal-toggle-$i'),
            dense: true,
            minTileHeight: AppSizes.minTapTarget,
            leading: const ResultBadge(passed: null),
            title: Text(
              AppStrings.toggleGoal(names(t.load), [
                for (final s in t.switches) names(s),
              ]),
            ),
          ),
      ],
    );
  }
}
