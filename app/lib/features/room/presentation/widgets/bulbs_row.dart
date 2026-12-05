import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import 'glass_bulb.dart';

/// The 3 glass bulbs (design canvas, "Bulb reward") with a label under each, so they never rely on colour.
class BulbsRow extends StatelessWidget {
  const BulbsRow({super.key, required this.bulbs});

  final Bulbs bulbs;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: AppSizes.gutter,
      children: [
        _Bulb(
          lit: bulbs.solved,
          label: AppStrings.solved,
          width: AppSizes.bulbWidth,
        ),
        _Bulb(
          lit: bulbs.withinPar,
          label: AppStrings.withinPar,
          width: AppSizes.bulbWidthCentre,
        ),
        _Bulb(
          lit: bulbs.noHints,
          label: AppStrings.noHints,
          width: AppSizes.bulbWidth,
        ),
      ],
    );
  }
}

class _Bulb extends StatelessWidget {
  const _Bulb({required this.lit, required this.label, required this.width});

  final bool lit;
  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label ${lit ? AppStrings.on : AppStrings.off}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassBulb(lit: lit, width: width),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
