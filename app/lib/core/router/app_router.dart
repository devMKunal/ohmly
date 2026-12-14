import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/chapter_finale/presentation/screen/chapter_finale_screen.dart';
import '../../features/level_editor/presentation/screen/level_editor_screen.dart';
import '../../features/room/presentation/screen/room_list_screen.dart';
import '../../features/room/presentation/screen/room_screen.dart';
import '../../features/town/presentation/screen/street_screen.dart';
import '../../features/town/presentation/screen/town_screen.dart';
import '../config/flavor.dart';
import 'routes.dart';

/// Routes. Home is the town; a chapter's street (with its finale under
/// it) and the All levels list sit under it, so Back from either returns
/// to the town. Notebook and settings join as their features land. A new
/// router per app instance, so tests never share navigation state.
/// [observers] watch the root navigator (the town uses one to reload when
/// the player returns).
GoRouter createAppRouter({
  List<NavigatorObserver> observers = const [],
}) => GoRouter(
  observers: observers,
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) {
        final reveal = int.tryParse(
          state.uri.queryParameters[Routes.revealParam] ?? '',
        );
        // A new reveal is a new screen; pages above keep the town.
        return TownScreen(key: ValueKey('town-$reveal'), revealing: reveal);
      },
      routes: [
        GoRoute(
          path: Routes.street,
          builder: (context, state) => StreetScreen(
            // A new arrival is a new screen, even on the same street.
            key: ValueKey(state.uri.toString()),
            chapter:
                int.tryParse(state.pathParameters[Routes.chapterParam]!) ?? 1,
            arriving: state.uri.queryParameters[Routes.arriveParam],
          ),
          routes: [
            GoRoute(
              path: Routes.finale,
              builder: (context, state) => ChapterFinaleScreen(
                chapter:
                    int.tryParse(state.pathParameters[Routes.chapterParam]!) ??
                    1,
              ),
            ),
          ],
        ),
        GoRoute(
          path: Routes.levels,
          builder: (context, state) => const RoomListScreen(),
        ),
      ],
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
