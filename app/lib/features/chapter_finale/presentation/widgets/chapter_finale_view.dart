import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../room/presentation/widgets/glass_bulb.dart';
import '../../../town/domain/entities/town.dart';
import '../../domain/entities/chapter_finale.dart';
import '../bloc/chapter_finale_cubit.dart';
import '../bloc/chapter_finale_state.dart';
import 'festival_lights.dart';
import 'finale_street.dart';

/// The chapter finale (Dev, Dec 8; design board "Chapter progress +
/// chapter finale", frame 2): the finished street with every home lit,
/// festival lights and sparks, the chapter's bulb total, then Open the
/// next area (the town shows it lighting up) or Back to the street.
class ChapterFinaleView extends StatelessWidget {
  const ChapterFinaleView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChapterFinaleCubit, ChapterFinaleState>(
      builder: (context, state) => switch (state) {
        ChapterFinaleLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        // Replaced by the localized message in week 6.
        ChapterFinaleFailed(:final failure) => Center(
          child: Text(failure.messageKey),
        ),
        ChapterFinaleReady(:final finale) => _Finale(finale: finale),
      },
    );
  }
}

class _Finale extends StatelessWidget {
  const _Finale({required this.finale});

  final ChapterFinale finale;

  @override
  Widget build(BuildContext context) {
    final area = finale.area;
    final next = finale.nextArea;
    final text = Theme.of(context).textTheme;
    final name = AppStrings.areaNames[area.chapter] ?? '';
    return Stack(
      children: [
        Positioned.fill(
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            child: FinaleStreet(area: area),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.4),
                radius: 0.9,
                colors: [FinaleColors.warmth, FinaleColors.warmthClear],
              ),
            ),
          ),
        ),
        Positioned.fill(child: FestivalLights(seed: area.chapter)),
        Positioned.fill(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.passContentMaxWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.gutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSizes.gutter * 0.6,
                    children: [
                      Text(
                        AppStrings.chapterComplete(area.chapter).toUpperCase(),
                        textAlign: TextAlign.center,
                        style: text.labelLarge?.copyWith(
                          color: PassColors.caption,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        AppStrings.areaLit(name),
                        textAlign: TextAlign.center,
                        style: text.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Spacer(),
                      _Score(area: area),
                      if (next != null)
                        FilledButton(
                          key: const ValueKey('finale-next-area'),
                          onPressed: () =>
                              context.go(Routes.townRevealing(next.chapter)),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(
                              AppSizes.minTapTarget + 8,
                            ),
                          ),
                          child: const Text(AppStrings.openNextArea),
                        )
                      else ...[
                        Text(
                          AppStrings.moreAreasSoon,
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(
                            color: PassColors.muted,
                          ),
                        ),
                        FilledButton(
                          key: const ValueKey('finale-town'),
                          onPressed: () => context.go(Routes.home),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(
                              AppSizes.minTapTarget + 8,
                            ),
                          ),
                          child: const Text(AppStrings.backToTown),
                        ),
                      ],
                      TextButton(
                        key: const ValueKey('finale-street'),
                        onPressed: () =>
                            context.go(Routes.streetFor(area.chapter)),
                        child: const Text(AppStrings.backToStreet),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The chapter's bulb total and homes lit, on a dark card.
class _Score extends StatelessWidget {
  const _Score({required this.area});

  final ChapterArea area;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FinaleColors.card,
        borderRadius: BorderRadius.circular(AppSizes.passStripRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.gutter * 0.75),
        child: Column(
          spacing: AppSizes.gutter / 2,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSizes.gutter / 2,
              children: [
                const GlassBulb(
                  lit: true,
                  width: AppSizes.bulbWidth * AppSizes.finaleBulbScale,
                ),
                Text(
                  AppStrings.bulbsOf(area.bulbs, ChapterArea.maxBulbs),
                  key: const ValueKey('finale-bulbs'),
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            Text(
              AppStrings.homesLitOf(area.solved, area.homes.length),
              style: text.bodyMedium,
            ),
            Text(
              AppStrings.finaleNote,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: PassColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
