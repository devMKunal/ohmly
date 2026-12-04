import 'fitting_kind.dart';
import 'terminal.dart';

/// One fitting placed in a level's room, at a named scene anchor.
final class Fitting {
  const Fitting({required this.id, required this.kind, required this.anchor});

  final String id;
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
