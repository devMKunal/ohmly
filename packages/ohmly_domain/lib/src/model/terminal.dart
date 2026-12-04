/// A named screw on one fitting, written `fittingId.terminal` (for example
/// `s1.C` or `db.P`).
final class TerminalRef implements Comparable<TerminalRef> {
  const TerminalRef(this.fittingId, this.terminal);

  /// Parses `fittingId.terminal`. Throws [FormatException] otherwise.
  factory TerminalRef.parse(String text) {
    final dot = text.indexOf('.');
    if (dot <= 0 ||
        dot == text.length - 1 ||
        text.indexOf('.', dot + 1) != -1) {
      throw FormatException('Expected "fitting.terminal"', text);
    }
    return TerminalRef(text.substring(0, dot), text.substring(dot + 1));
  }

  final String fittingId;
  final String terminal;

  @override
  bool operator ==(Object other) =>
      other is TerminalRef &&
      other.fittingId == fittingId &&
      other.terminal == terminal;

  @override
  int get hashCode => Object.hash(fittingId, terminal);

  @override
  int compareTo(TerminalRef other) => toString().compareTo(other.toString());

  @override
  String toString() => '$fittingId.$terminal';
}
