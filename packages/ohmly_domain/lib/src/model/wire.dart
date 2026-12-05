import 'terminal.dart';

/// A wire between two screws. Unordered: `Wire(a, b) == Wire(b, a)`.
final class Wire {
  /// Stores the ends in a fixed order so equal wires compare equal.
  factory Wire(TerminalRef a, TerminalRef b) {
    if (a == b) {
      throw ArgumentError('A wire needs two different terminals, got $a twice');
    }
    return a.compareTo(b) <= 0 ? Wire._(a, b) : Wire._(b, a);
  }

  /// Parses `["db.P", "s1.C"]` as used in level files.
  factory Wire.parse(String a, String b) =>
      Wire(TerminalRef.parse(a), TerminalRef.parse(b));

  const Wire._(this.a, this.b);

  final TerminalRef a;
  final TerminalRef b;

  /// Both ends in one box: drawn as a short arch, skipped by the lane router.
  bool get isJumper => a.fittingId == b.fittingId;

  bool touches(TerminalRef t) => a == t || b == t;

  /// The end that is not [t]. Throws [ArgumentError] if [t] is not an end.
  TerminalRef other(TerminalRef t) {
    if (t == a) return b;
    if (t == b) return a;
    throw ArgumentError.value(t, 't', 'Not an end of $this');
  }

  @override
  bool operator ==(Object other) =>
      other is Wire && other.a == a && other.b == b;

  @override
  int get hashCode => Object.hash(a, b);

  @override
  String toString() => '$a-$b';
}
