import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import 'chapter_progress.dart';

/// What the pass screen shows once Walk · Test passes (design canvas
/// "WireA2Lit"): the room with its lamps lit and the wiring as a circuit
/// diagram.
class RoomPass extends Equatable {
  const RoomPass({
    required this.litStates,
    required this.lit,
    required this.live,
    required this.diagram,
    this.nextLevelId,
    this.chapter,
  });

  /// Switch positions that light the most lamps; the room is shown in them
  /// (the room's own switches stay where the player left them).
  final Map<String, int> litStates;

  /// What the room does in [litStates]: lamp brightness and so on.
  final SimResult lit;

  /// Wires carrying current in [litStates], each with the end the current
  /// enters from.
  final Map<Wire, TerminalRef> live;

  /// The player's wiring as a diagram, or null when it cannot be drawn
  /// cleanly (the screen then shows the room alone).
  final Schematic? diagram;

  /// The level Next level opens, once known; null hides the button.
  final String? nextLevelId;

  /// The level's chapter, once the pass is saved; null shows no street of
  /// homes (showcase rooms, or the town could not be read).
  final ChapterProgress? chapter;

  /// This pass with what is known once it is saved.
  RoomPass withFollowUp({String? nextLevelId, ChapterProgress? chapter}) =>
      RoomPass(
        litStates: litStates,
        lit: lit,
        live: live,
        diagram: diagram,
        nextLevelId: nextLevelId,
        chapter: chapter,
      );

  @override
  List<Object?> get props => [
    litStates,
    lit,
    live,
    diagram,
    nextLevelId,
    chapter,
  ];
}
