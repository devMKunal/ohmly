import 'package:ohmly_domain/ohmly_domain.dart';

import 'blueprint.dart';

/// Writes a recipe's Walk · Test cases: every position of its switches
/// (all off first), and in each one every load bright or off as its
/// [LoadControl] says. Bright, not just on, so lamps wired in series
/// (dim) fail, as in chapter 1.
///
/// Only SP switches are supported for now: two-way and intermediate rooms
/// test toggles and walks, which recipes cannot describe yet.
final class CaseBuilder {
  const CaseBuilder();

  List<Scenario> build(LevelRecipe recipe) {
    final switches = [
      for (final f in recipe.fittings)
        if (f.kind.isSwitch) f,
    ];
    for (final s in switches) {
      if (s.kind != FittingKinds.switch1) {
        throw ArgumentError.value(
          s.kind.id,
          s.id,
          'Only SP switches can be generated yet',
        );
      }
    }
    return [
      for (var bits = 0; bits < 1 << switches.length; bits++)
        _case(recipe, {
          for (var i = 0; i < switches.length; i++)
            switches[i].id: (bits >> (switches.length - 1 - i)) & 1,
        }),
    ];
  }

  Scenario _case(LevelRecipe recipe, Map<String, int> positions) => Scenario(
    switches: positions,
    expect: recipe.control.map(
      (load, control) => MapEntry(load, switch (control) {
        AlwaysOn() => ExpectedLoad.bright,
        KeptOff() => ExpectedLoad.off,
        FollowsSwitch(:final switchId) =>
          positions[switchId] == 1 ? ExpectedLoad.bright : ExpectedLoad.off,
      }),
    ),
  );
}
