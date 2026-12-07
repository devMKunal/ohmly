import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/config/flavor.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/router/routes.dart';
import '../../../town/presentation/widgets/svg_art.dart';
import '../bloc/room_list_cubit.dart';
import '../bloc/room_list_state.dart';
import 'saved_bulbs.dart';

class RoomListView extends StatelessWidget {
  const RoomListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomListCubit, RoomListState>(
      builder: (context, state) => switch (state) {
        RoomListLoading() => const Center(child: CircularProgressIndicator()),
        // Replaced by the localized message in week 6.
        RoomListFailed(:final failure) => Center(
          child: Text(failure.messageKey),
        ),
        RoomListReady(:final rooms, :final progress, :final locked) =>
          ListView.builder(
            itemCount: rooms.length,
            itemBuilder: (context, i) {
              final room = rooms[i];
              final isLocked = locked.contains(room.id);
              return ListTile(
                title: Text(room.title),
                subtitle: isLocked ? const Text(AppStrings.lockedLevel) : null,
                trailing: isLocked
                    ? const SvgArt(
                        AssetPaths.iconLock,
                        width: TownLook.headerIcon,
                        height: TownLook.headerIcon,
                      )
                    : SavedBulbs(bulbs: progress[room.id]?.bulbs ?? Bulbs.none),
                // Dev builds still open locked rooms, for testing.
                onTap: isLocked && !Flavor.isDev
                    ? null
                    : () async {
                        final cubit = context.read<RoomListCubit>();
                        await context.push(Routes.roomFor(room.id));
                        await cubit.load();
                      },
              );
            },
          ),
      },
    );
  }
}
