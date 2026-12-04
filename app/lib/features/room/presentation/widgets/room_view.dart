import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';
import 'lamp_view.dart';
import 'switch_view.dart';

/// Draws whatever [RoomBloc] above it says. No DI, so widget tests can
/// provide any bloc.
class RoomView extends StatelessWidget {
  const RoomView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomBloc, RoomState>(
      builder: (context, state) => switch (state) {
        RoomLoading() => const Center(child: CircularProgressIndicator()),
        // Replaced by the localized message in week 6.
        RoomLoadFailed(:final failure) => Center(
          child: Text(failure.messageKey),
        ),
        RoomReady(:final room, :final switchStates, :final check) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSizes.gutter * 1.5,
            children: [
              for (final load in room.loads)
                LampView(label: load.id, on: check.loadsOn[load.id] ?? false),
              for (final s in room.switches)
                SwitchView(
                  label: s.id,
                  state: switchStates[s.id] ?? 0,
                  onTap: () =>
                      context.read<RoomBloc>().add(SwitchFlipped(s.id)),
                ),
            ],
          ),
        ),
      },
    );
  }
}
