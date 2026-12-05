import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import 'room_scene_view.dart';

/// A small crop of the painted room centred on one fitting, with an amber
/// ring round it: "you are here" beside the close-up's checklist.
class SceneThumbnail extends StatelessWidget {
  const SceneThumbnail({
    super.key,
    required this.scene,
    required this.lanes,
    required this.fittings,
    required this.routes,
    required this.roles,
    this.live = const {},
    this.switchStates = const {},
    required this.loads,
    required this.fittingId,
  });

  final SceneRef scene;
  final LaneMap lanes;
  final List<Fitting> fittings;
  final List<RoutedWire> routes;
  final Map<Wire, WireRole> roles;
  final Map<Wire, TerminalRef> live;
  final Map<String, int> switchStates;
  final Map<String, LoadState> loads;
  final String fittingId;

  @override
  Widget build(BuildContext context) {
    const box = AppSizes.closeUpThumb;
    const width = AppSizes.closeUpThumbSceneWidth;
    final height = width * scene.height / scene.width;
    final perMetre = width / scene.width;
    final fitting = fittings.where((f) => f.id == fittingId).firstOrNull;
    final node = switch (lanes.ports[fitting?.anchor]) {
      null => null,
      final id => lanes.nodes[id],
    };
    final centre = node == null
        ? Offset(width / 2, height / 2)
        : Offset(node.x * perMetre, (scene.height - node.y) * perMetre);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radius * 1.5),
      child: SizedBox.fromSize(
        size: box,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: box.width / 2 - centre.dx,
              top: box.height / 2 - centre.dy,
              width: width,
              height: height,
              child: IgnorePointer(
                child: RoomSceneView(
                  scene: scene,
                  lanes: lanes,
                  fittings: fittings,
                  routes: routes,
                  roles: roles,
                  live: live,
                  loads: loads,
                  openFittingId: null,
                  onOpen: (_) {},
                  switchStates: switchStates,
                ),
              ),
            ),
            Center(
              child: Container(
                width: AppSizes.closeUpThumbRing * 2,
                height: AppSizes.closeUpThumbRing * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: SceneColors.focus, width: 4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
