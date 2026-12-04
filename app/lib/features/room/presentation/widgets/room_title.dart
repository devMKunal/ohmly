import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/room_bloc.dart';
import '../bloc/room_state.dart';

/// The room's title in the app bar once it has loaded.
class RoomTitle extends StatelessWidget {
  const RoomTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final title = context.select<RoomBloc, String>(
      (b) => switch (b.state) {
        RoomReady(:final room) => room.title,
        _ => '',
      },
    );
    return Text(title);
  }
}
