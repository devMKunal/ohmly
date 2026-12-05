import 'package:go_router/go_router.dart';

import '../../features/level_editor/presentation/screen/level_editor_screen.dart';
import '../../features/room/presentation/screen/room_list_screen.dart';
import '../config/flavor.dart';
import '../../features/room/presentation/screen/room_screen.dart';
import 'routes.dart';

/// Routes. Town, street, notebook and settings join as their features land;
/// until the town exists, home is the plain room list. A new router per
/// app instance, so tests never share navigation state.
GoRouter createAppRouter() => GoRouter(
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => const RoomListScreen(),
    ),
    GoRoute(
      path: Routes.room,
      builder: (context, state) =>
          RoomScreen(roomId: state.pathParameters['roomId']!),
    ),
    if (Flavor.isDev)
      GoRoute(
        path: Routes.editor,
        builder: (context, state) => const LevelEditorScreen(),
      ),
  ],
);
