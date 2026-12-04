import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injector.dart';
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
        appBar: AppBar(title: const Text(AppStrings.allRooms)),
        body: const RoomListView(),
      ),
    );
  }
}
