import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// A failed Walk · Test row played again slowly: the room before the flip
/// (if any), the room after it, and where the walker stands.
class CaseReplay extends Equatable {
  const CaseReplay({
    required this.index,
    required this.after,
    required this.expect,
    required this.wrongLoads,
    this.unsafe = false,
    this.before,
    this.stop,
    this.flipped,
  });

  /// The row replayed: a walk step, or a case on levels without a walk.
  final int index;

  /// The room as the case leaves it; its live wires are the current path.
  final RoomMoment after;

  /// The room just before the flip, or null when nothing is flipped.
  final RoomMoment? before;

  /// Where the walker stands, or null on levels without a walk.
  final WalkPoint? stop;

  /// The switch flipped in this row, if any.
  final String? flipped;
  final Map<String, ExpectedLoad> expect;
  final List<String> wrongLoads;

  /// A switch on the neutral, on a level where that fails.
  final bool unsafe;

  @override
  List<Object?> get props => [
    index,
    after,
    before,
    stop,
    flipped,
    expect,
    wrongLoads,
    unsafe,
  ];
}
