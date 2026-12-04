import 'package:go_router/go_router.dart';

import '../../features/room/presentation/screen/room_screen.dart';
import 'routes.dart';

/// Routes. Town, street, notebook and settings join as their features land.
final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: Routes.home,
      redirect: (context, state) => Routes.roomFor('demo_one_lamp'),
    ),
    GoRoute(
      path: Routes.room,
      builder: (context, state) =>
          RoomScreen(roomId: state.pathParameters['roomId']!),
    ),
  ],
);
