import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// The 3 glass bulbs with a label under each, so they never rely on colour.
class BulbsRow extends StatelessWidget {
  const BulbsRow({super.key, required this.bulbs});

  final Bulbs bulbs;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSizes.gutter,
      children: [
        _Bulb(lit: bulbs.solved, label: AppStrings.solved),
        _Bulb(lit: bulbs.withinPar, label: AppStrings.withinPar),
        _Bulb(lit: bulbs.noHints, label: AppStrings.noHints),
      ],
    );
  }
}

class _Bulb extends StatelessWidget {
  const _Bulb({required this.lit, required this.label});

  final bool lit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label ${lit ? AppStrings.on : AppStrings.off}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            lit ? Icons.lightbulb : Icons.lightbulb_outline,
            color: lit ? OhmlyColors.lamp : Colors.white38,
          ),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
