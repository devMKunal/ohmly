/// How a load looks: lamps glow at three levels, fans spin or not.
enum LoadState { off, dim, bright }

/// A safety problem found in one test case.
sealed class SafetyWarning {
  const SafetyWarning(this.fittingId);

  final String fittingId;
}

/// The load is off but one of its terminals is still on phase: the switch
/// is in the neutral, so the lamp holder stays live.
///
/// Standard: single-pole switches go in the phase (line) conductor only
/// (IS 732; BS 7671 Reg. 643.6). See docs/wiring-standards.md.
final class SwitchOnNeutral extends SafetyWarning {
  const SwitchOnNeutral(super.fittingId);

  @override
  bool operator ==(Object other) =>
      other is SwitchOnNeutral && other.fittingId == fittingId;

  @override
  int get hashCode => Object.hash(SwitchOnNeutral, fittingId);

  @override
  String toString() => 'SwitchOnNeutral($fittingId)';
}

/// The load is off but one of its terminals is still on phase, in a room
/// with no switch: its path back to neutral is open (a missing or broken
/// neutral), so the lamp holder is live although the lamp is dark.
///
/// Same hazard as [SwitchOnNeutral] (a live holder when the lamp is off),
/// reported apart so the game does not blame a switch the room lacks.
/// See docs/wiring-standards.md.
final class LiveHolderOpenCircuit extends SafetyWarning {
  const LiveHolderOpenCircuit(super.fittingId);

  @override
  bool operator ==(Object other) =>
      other is LiveHolderOpenCircuit && other.fittingId == fittingId;

  @override
  int get hashCode => Object.hash(LiveHolderOpenCircuit, fittingId);

  @override
  String toString() => 'LiveHolderOpenCircuit($fittingId)';
}

/// A load's L screw is wired straight to the supply neutral (its L and N
/// are swapped). It still lights and the switch is still in the phase.
///
/// Standard: a warning only. BS 7671 Reg. 643.6 requires polarity at
/// Edison screw holders (centre contact on line); B22 bayonet holders
/// (IS 1258) have two identical pins. See docs/wiring-standards.md.
final class LampPolaritySwapped extends SafetyWarning {
  const LampPolaritySwapped(super.fittingId);

  @override
  bool operator ==(Object other) =>
      other is LampPolaritySwapped && other.fittingId == fittingId;

  @override
  int get hashCode => Object.hash(LampPolaritySwapped, fittingId);

  @override
  String toString() => 'LampPolaritySwapped($fittingId)';
}

/// What the room does for one set of switch positions.
final class SimResult {
  const SimResult({
    required this.mcbTripped,
    required this.loads,
    required this.voltages,
    required this.warnings,
  });

  /// Phase and neutral joined directly: the MCB trips, every load is off.
  final bool mcbTripped;

  /// Load fitting id to its state.
  final Map<String, LoadState> loads;

  /// Load fitting id to the voltage across it (0 to 1; 1 = full supply).
  final Map<String, double> voltages;

  final List<SafetyWarning> warnings;

  bool isOn(String loadId) => (loads[loadId] ?? LoadState.off) != LoadState.off;

  @override
  bool operator ==(Object other) =>
      other is SimResult &&
      other.mcbTripped == mcbTripped &&
      _mapEquals(other.loads, loads) &&
      _mapEquals(other.voltages, voltages) &&
      _listEquals(other.warnings, warnings);

  @override
  int get hashCode => Object.hash(
    mcbTripped,
    Object.hashAllUnordered(
      loads.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAll(warnings),
  );

  @override
  String toString() =>
      'SimResult(tripped: $mcbTripped, loads: $loads, warnings: $warnings)';
}

bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length &&
    a.entries.every((e) => b.containsKey(e.key) && b[e.key] == e.value);

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
