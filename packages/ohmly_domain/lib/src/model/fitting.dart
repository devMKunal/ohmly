import 'fitting_kind.dart';
import 'terminal.dart';

/// One fitting placed in a level's room, at a named scene anchor.
final class Fitting {
  const Fitting({
    required this.id,
    required this.kind,
    required this.anchor,
    this.name,
  });

  /// Stable id used by wires, cases, saves and hints (`lamp1`, `s1`).
  final String id;

  /// What the player reads, for example "Porch lamp"; null shows [id].
  /// Level files will hold an l10n key here, like the level title.
  final String? name;

  /// [name], or [id] when the level gives none.
  String get label => name ?? id;
  final FittingKind kind;

  /// The scene anchor it sits on, for example `ground_wall_stair`.
  final String anchor;

  /// Every screw on this fitting.
  Iterable<TerminalRef> get terminalRefs =>
      kind.terminals.map((t) => TerminalRef(id, t));

  TerminalRef terminal(String name) {
    if (!kind.hasTerminal(name)) {
      throw ArgumentError.value(name, 'name', 'No such terminal on $id');
    }
    return TerminalRef(id, name);
  }
}
