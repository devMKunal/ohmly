import 'package:ohmly_domain/ohmly_domain.dart';

/// What the player reads for each fitting id: the level's name for it
/// ("Porch lamp"), or the id when the level gives none. Ids stay the
/// stable keys in wires, cases and saves; only the words change.
class FittingNames {
  const FittingNames(this._byId);

  FittingNames.of(Iterable<Fitting> fittings)
    : _byId = {for (final f in fittings) f.id: ?f.name};

  /// No names: every id reads as itself.
  static const none = FittingNames({});

  final Map<String, String> _byId;

  String call(String id) => _byId[id] ?? id;

  /// For walk lines, where a bare id reads better in capitals: the name,
  /// or `S1` for an unnamed `s1`.
  /// A screw: `Porch lamp L`, or `lamp1.L` when the fitting has no name.
  String screw(TerminalRef t) => switch (_byId[t.fittingId]) {
    final name? => '$name ${t.terminal}',
    null => '$t',
  };

  String spoken(String id) => _byId[id] ?? id.toUpperCase();
}
