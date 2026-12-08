import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injector.dart';
import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';
import '../widgets/room_title.dart';
import '../widgets/room_view.dart';

/// Route entry: creates the bloc and hands it to [RoomView], with the app
/// bar except while the pass screen shows. The only place
/// in the feature that touches the service locator.
class RoomScreen extends StatelessWidget {
  const RoomScreen({super.key, required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RoomBloc>()..add(RoomStarted(roomId)),
      // The pass screen fills the whole screen, under the status bar too,
      // with no app bar (Dev, Dec 8, option B).
      child: BlocSelector<RoomBloc, RoomState, bool>(
        selector: (state) => state is RoomReady && state.showsPass,
        builder: (context, passing) => passing
            ? const Scaffold(body: RoomView())
            : Scaffold(
                appBar: AppBar(title: const RoomTitle()),
                body: const SafeArea(child: RoomView()),
              ),
      ),
    );
  }
}
