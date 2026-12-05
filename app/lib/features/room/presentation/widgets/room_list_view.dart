import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/router/routes.dart';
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
        RoomListReady(:final rooms, :final progress) => ListView.builder(
          itemCount: rooms.length,
          itemBuilder: (context, i) => ListTile(
            title: Text(rooms[i].title),
            trailing: SavedBulbs(
              bulbs: progress[rooms[i].id]?.bulbs ?? Bulbs.none,
            ),
            onTap: () async {
              final cubit = context.read<RoomListCubit>();
              await context.push(Routes.roomFor(rooms[i].id));
              await cubit.load();
            },
          ),
        ),
      },
    );
  }
}
