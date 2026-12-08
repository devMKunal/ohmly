/// A point on the circuit diagram, in grid units (x right, y down).
final class GridPoint {
  const GridPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  bool operator ==(Object other) =>
      other is GridPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x, $y)';
}

/// One thing drawn on the circuit diagram.
///
/// Symbols follow IS 2032 / IEC 60617 and are drawn in their rest position
/// (switches at state 0, as IEC 61082-1 draws circuit diagrams); see
/// docs/wiring-standards.md.
sealed class SchematicPart {
  const SchematicPart();
}

/// A run of conductor between symbols, drawn in the wall's colours: phase
/// red and solid, neutral black and dashed.
final class SchematicWire extends SchematicPart {
  const SchematicWire(this.points, {required this.neutral});

  final List<GridPoint> points;
  final bool neutral;
}

/// Conductors joined at a point (junction dot). A crossing without a dot
/// is never drawn: the layout has none.
final class SchematicDot extends SchematicPart {
  const SchematicDot(this.at, {required this.neutral});

  final GridPoint at;
  final bool neutral;
}

/// The supply's phase or neutral, labelled where its line starts.
final class SchematicSupply extends SchematicPart {
  const SchematicSupply(this.terminal, this.at);

  /// `P` or `N`.
  final String terminal;
  final GridPoint at;
}

/// A symbol for one fitting, with the point its name is centred on.
sealed class SchematicSymbol extends SchematicPart {
  const SchematicSymbol(this.fittingId, this.labelAt);

  final String fittingId;
  final GridPoint labelAt;
}

/// A lamp (a load): a circle with a cross, between [from] and [to].
final class SchematicLamp extends SchematicSymbol {
  const SchematicLamp(super.fittingId, super.labelAt, this.from, this.to);

  final GridPoint from;
  final GridPoint to;

  GridPoint get centre => GridPoint((from.x + to.x) / 2, from.y);
}

/// A one-way switch: an open make contact between [from] and [to].
final class SchematicSwitch extends SchematicSymbol {
  const SchematicSwitch(super.fittingId, super.labelAt, this.from, this.to);

  final GridPoint from;
  final GridPoint to;
}

/// A two-way switch: blade on [common] resting on its L1 way.
final class SchematicChangeover extends SchematicSymbol {
  const SchematicChangeover(
    super.fittingId,
    super.labelAt, {
    required this.common,
    required this.pivot,
    required this.l1,
    required this.l2,
  });

  /// Where the common wire meets the symbol.
  final GridPoint common;

  /// The blade's pivot.
  final GridPoint pivot;

  /// The L1 and L2 contacts; the blade rests on [l1].
  final GridPoint l1;
  final GridPoint l2;
}

/// An intermediate switch: two straight links at rest, the crossed pair a
/// flip makes drawn faint. [top] and [bottom] are the straight links.
final class SchematicIntermediate extends SchematicSymbol {
  const SchematicIntermediate(
    super.fittingId,
    super.labelAt, {
    required this.top,
    required this.bottom,
  });

  final (GridPoint, GridPoint) top;
  final (GridPoint, GridPoint) bottom;
}

/// A screw name written beside a conductor (traveller `L1`, `L2`).
final class SchematicTag extends SchematicPart {
  const SchematicTag(this.text, this.at);

  final String text;
  final GridPoint at;
}

/// The player's wiring as a clean circuit diagram: supply on the left,
/// every lamp's way back to N on one bus on the right, no crossings.
final class Schematic {
  const Schematic({
    required this.width,
    required this.height,
    required this.parts,
  });

  /// The extent in grid units, from (0, 0).
  final double width;
  final double height;
  final List<SchematicPart> parts;

  Iterable<SchematicSymbol> get symbols => parts.whereType<SchematicSymbol>();
}
