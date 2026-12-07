import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../art/town_layout.dart';
import '../bloc/street_cubit.dart';
import '../bloc/street_state.dart';
import 'street_scene.dart';

/// Draws whatever [StreetCubit] above it says: the street scaled to the
/// screen's width and grown upwards to its height, edge to edge under the
/// system bars. Returning from a room reloads it, so new lights show.
class StreetView extends StatelessWidget {
  const StreetView({super.key, required this.chapter});

  final int chapter;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreetCubit, StreetState>(
      builder: (context, state) => switch (state) {
        StreetLoading() => const Center(child: CircularProgressIndicator()),
        // Replaced by the localized message in week 6.
        StreetFailed(:final failure) => Center(child: Text(failure.messageKey)),
        StreetReady(:final area) when !area.isOpen => const Center(
          child: Text(AppStrings.chapterLocked),
        ),
        StreetReady(:final area, :final arriving) => LayoutBuilder(
          builder: (context, box) {
            final fit = StreetLayout.fit(box.maxWidth, box.maxHeight);
            return ColoredBox(
              color: StreetColors.skyTop,
              // Tight, so the scene scales up as well as down.
              child: SizedBox.expand(
                child: FittedBox(
                  child: StreetScene(
                    area: area,
                    arriving: arriving,
                    height: fit.height,
                    insets: MediaQuery.paddingOf(context) / fit.scale,
                    onArrived: context.read<StreetCubit>().arrivalShown,
                    onBack: () => _back(context),
                    onPlay: (id) async {
                      final cubit = context.read<StreetCubit>();
                      await context.push(Routes.roomFor(id));
                      await cubit.load(chapter);
                    },
                  ),
                ),
              ),
            );
          },
        ),
      },
    );
  }

  /// Back to the town: pop when it is under this page, else go there (the
  /// street was reached straight from a room).
  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }
}
