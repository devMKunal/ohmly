import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'scene_bulb.dart';

/// One lamp in a result row: a small bulb drawn as it really was (off, dim
/// or bright), its name and state. A wrong lamp gets an orange border and
/// says what it should have been, so the row needs no sentence.
class LampStateChip extends StatelessWidget {
  const LampStateChip({
    super.key,
    required this.name,
    required this.actual,
    this.shouldBe,
  });

  final String name;
  final LoadState actual;

  /// What the case wanted, when the lamp got it wrong; null when right.
  final ExpectedLoad? shouldBe;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.labelMedium;
    final wrong = shouldBe != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(
          color: wrong ? OhmlyColors.fail : ResultColors.border,
          width: wrong ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.gutter / 3,
          vertical: AppSizes.gutter / 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSizes.gutter / 4,
          children: [
            SizedBox(
              width: AppSizes.chipBulb.width,
              height: AppSizes.chipBulb.height,
              child: CustomPaint(painter: SceneBulbPainter(state: actual)),
            ),
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$name '),
                    TextSpan(
                      text: AppStrings.loadWord(actual).toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    if (shouldBe case final e?)
                      TextSpan(
                        text:
                            ' · ${AppStrings.shouldBeShort(AppStrings.expectWord(e).toUpperCase())}',
                        style: const TextStyle(color: OhmlyColors.lamp),
                      ),
                  ],
                ),
                style: text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
