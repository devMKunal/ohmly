import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../room/presentation/widgets/glass_bulb.dart';
import 'svg_art.dart';

/// Over the town: the Ω logo, the bulb total and the All levels side door.
class TownHeader extends StatelessWidget {
  const TownHeader({super.key, required this.bulbs, required this.onAllLevels});

  final int bulbs;
  final VoidCallback onAllLevels;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.gutter,
        vertical: TownLook.chipPadV * 2,
      ),
      child: Row(
        spacing: TownLook.chipPadV,
        children: [
          const SvgArt(
            AssetPaths.logoMark,
            width: TownLook.logo,
            height: TownLook.logo,
          ),
          const Expanded(
            child: Text(
              AppStrings.appName,
              style: TextStyle(
                fontSize: TownLook.logoFont,
                fontWeight: FontWeight.w800,
                height: 1,
                color: OhmlyColors.paper,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: TownLook.chipPadH,
              vertical: TownLook.chipPadV,
            ),
            decoration: BoxDecoration(
              color: TownColors.chip,
              borderRadius: BorderRadius.circular(TownLook.headerButton),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: TownLook.chipPadV / 2,
              children: [
                const GlassBulb(lit: true, width: TownLook.bulbChipBulb),
                Text(
                  AppStrings.bulbsTotal(bulbs),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: OhmlyColors.paper,
                  ),
                ),
              ],
            ),
          ),
          HeaderButton(
            asset: AssetPaths.iconList,
            label: AppStrings.allLevelsButton,
            onPressed: onAllLevels,
          ),
        ],
      ),
    );
  }
}

/// A square dusk button holding one icon, as on the design's headers.
class HeaderButton extends StatelessWidget {
  const HeaderButton({
    super.key,
    required this.asset,
    required this.label,
    required this.onPressed,
  });

  final String asset;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: TownColors.chip,
        borderRadius: BorderRadius.circular(TownLook.chipRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(TownLook.chipRadius),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: TownLook.headerButton,
            child: Center(
              child: SvgArt(
                asset,
                width: TownLook.headerIcon,
                height: TownLook.headerIcon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
