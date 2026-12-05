import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../entities/room.dart';

/// Lays the room's wires along its lanes. Null when the room has no lane
/// map, so there is nothing to draw.
class RouteRoom {
  const RouteRoom(this._router);

  final LaneRouter _router;

  RouteResult? call(Room room) {
    final lanes = room.lanes;
    if (lanes == null) return null;
    return _router.route(
      map: lanes,
      fittings: room.fittings,
      wiring: room.wiring,
      spacing: AppSizes.laneSpacing,
    );
  }
}
