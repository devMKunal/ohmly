import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// The 3 glass bulbs for a finished Walk · Test.
class RateRoom {
  const RateRoom();

  Bulbs call(Room room, TestReport report, {required int hintsUsed}) =>
      BulbRating.rate(
        solved: report.passed,
        moves: room.wiring.placedCount,
        par: room.par,
        hintsUsed: hintsUsed,
      );
}
