import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/town.dart';

/// A warm glow pulsing round a newly opened area on the town (design board
/// "Chapter progress + chapter finale", frame 3), centred on its plot.
/// Still, at full glow, when animations are turned off.
class AreaRevealGlow extends StatefulWidget {
  const AreaRevealGlow({super.key});

  @override
  State<AreaRevealGlow> createState() => _AreaRevealGlowState();
}

class _AreaRevealGlowState extends State<AreaRevealGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.areaReveal,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        const r = AppSizes.revealGlowRadius;
        return SizedBox.square(
          dimension: r * 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  TownColors.glow.withValues(
                    alpha:
                        PassColors.revealGlowLow +
                        (PassColors.revealGlowHigh - PassColors.revealGlowLow) *
                            t,
                  ),
                  TownColors.glow.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// The card over the town's chapter sheet once a finale opened [area]:
/// "New area unlocked", its name and chapter, Start chapter (its street)
/// and Back to town (the plain town).
class AreaRevealCard extends StatelessWidget {
  const AreaRevealCard({
    super.key,
    required this.area,
    required this.onStart,
    required this.onDismiss,
  });

  final ChapterArea area;
  final VoidCallback onStart;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      key: const ValueKey('town-reveal'),
      decoration: BoxDecoration(
        color: OhmlyColors.dusk,
        borderRadius: BorderRadius.circular(TownLook.cardRadius),
        boxShadow: const [
          BoxShadow(
            color: StreetColors.shadow,
            blurRadius: TownLook.cardShadow,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.gutter / 2,
          children: [
            Text(
              AppStrings.newAreaUnlocked.toUpperCase(),
              textAlign: TextAlign.center,
              style: text.labelLarge?.copyWith(
                color: PassColors.caption,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              AppStrings.areaNames[area.chapter] ?? '',
              textAlign: TextAlign.center,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              '${AppStrings.chapterCaption(area.chapter)}. '
              '${AppStrings.newHomes(area.playable)}',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: PassColors.muted),
            ),
            FilledButton(
              key: const ValueKey('town-reveal-start'),
              onPressed: onStart,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.minTapTarget + 8),
              ),
              child: Text(AppStrings.startChapter(area.chapter)),
            ),
            TextButton(
              key: const ValueKey('town-reveal-dismiss'),
              onPressed: onDismiss,
              child: const Text(AppStrings.backToTown),
            ),
          ],
        ),
      ),
    );
  }
}
