import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/town_cubit.dart';
import '../bloc/town_state.dart';
import 'chapter_sheet.dart';
import 'town_header.dart';
import 'town_scene.dart';

/// Draws whatever [TownCubit] above it says: the town scaled to fit, the
/// header over its sky, the chapter sheet under it. The screen reloads the
/// cubit when the player comes back, so new bulbs show at once.
class TownView extends StatelessWidget {
  const TownView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TownCubit, TownState>(
      builder: (context, state) => switch (state) {
        TownLoading() => const Center(child: CircularProgressIndicator()),
        // Replaced by the localized message in week 6.
        TownFailed(:final failure) => Center(child: Text(failure.messageKey)),
        TownReady(:final town) => Column(
          children: [
            Expanded(
              child: Stack(
                // The town sits at the bottom; above it, more of its sky.
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, TownLook.skyMidStop, 1],
                          colors: [
                            TownColors.skyTop,
                            TownColors.skyMid,
                            TownColors.skyBottom,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: FittedBox(
                      alignment: Alignment.bottomCenter,
                      child: TownScene(
                        town: town,
                        onEnter: (c) => context.push(Routes.streetFor(c)),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: SafeArea(
                      bottom: false,
                      child: TownHeader(
                        bulbs: town.bulbs,
                        onAllLevels: () => context.push(Routes.levelsPath),
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: TownLook.sheetOverlap,
                    // The hint sits over the front plots: taps go through.
                    child: IgnorePointer(
                      child: Text(
                        AppStrings.tapLitArea,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: TownLook.sheetCaptionFont,
                          color: TownColors.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ChapterSheet(
              town: town,
              onPlay: (id) => context.push(Routes.roomFor(id)),
              onEnter: (c) => context.push(Routes.streetFor(c)),
            ),
          ],
        ),
      },
    );
  }
}
