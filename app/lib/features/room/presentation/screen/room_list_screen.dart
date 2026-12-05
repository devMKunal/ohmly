import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/flavor.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/editor_strings.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/router/routes.dart';
import '../bloc/room_list_cubit.dart';
import '../widgets/room_list_view.dart';

/// Route entry for the room list: creates the cubit, [RoomListView] renders.
class RoomListScreen extends StatelessWidget {
  const RoomListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RoomListCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.allRooms),
          actions: [
            // Dev builds only; prod drops the button and the route.
            if (Flavor.isDev)
              Builder(
                builder: (context) => TextButton(
                  onPressed: () async {
                    final cubit = context.read<RoomListCubit>();
                    await context.push(Routes.editor);
                    await cubit.load();
                  },
                  child: const Text(EditorStrings.open),
                ),
              ),
          ],
        ),
        body: const RoomListView(),
      ),
    );
  }
}
