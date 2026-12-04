import 'package:equatable/equatable.dart';

/// What the room does for one set of switch positions.
class RoomCheck extends Equatable {
  const RoomCheck({required this.loadsOn, required this.mcbTripped});

  /// Load fitting id to on or off.
  final Map<String, bool> loadsOn;

  /// Phase and neutral joined: the MCB trips and every load is off.
  final bool mcbTripped;

  @override
  List<Object?> get props => [loadsOn, mcbTripped];
}
