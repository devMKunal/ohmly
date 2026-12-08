import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../domain/entities/fitting_names.dart';

/// Words for walk steps and replayed rows: what the walker does, what each
/// lamp should do and what it did. English placeholders until the ARB
/// files land, like [AppStrings].
abstract final class WalkWords {
  /// "The lamp" in a room with one load, else the load's name.
  static String load(
    String id,
    int loadCount, [
    FittingNames names = FittingNames.none,
  ]) => loadCount == 1 ? AppStrings.theLamp : names.spoken(id);

  static String expected(ExpectedLoad e) => switch (e) {
    ExpectedLoad.on => AppStrings.on,
    ExpectedLoad.off => AppStrings.off,
    ExpectedLoad.dim => 'DIM',
    ExpectedLoad.bright => 'BRIGHT',
  };

  static String actual(LoadState s) => switch (s) {
    LoadState.off => AppStrings.off,
    LoadState.dim => 'DIM',
    LoadState.bright => AppStrings.on,
  };

  /// Row title: "1. Start", "2. Flip S1".
  static String title(
    int index,
    String? flipped, [
    FittingNames names = FittingNames.none,
  ]) =>
      '${index + 1}. ${flipped == null ? AppStrings.start : AppStrings.flipRow(names.spoken(flipped))}';

  /// What the walker does at this step.
  static String action(
    String? flipped, [
    FittingNames names = FittingNames.none,
  ]) => flipped == null
      ? AppStrings.walkComesIn(AppStrings.walker)
      : AppStrings.walkFlips(AppStrings.walker, names.spoken(flipped));

  /// What the loads should do: "The lamp should be ON."
  static String expectation(
    Map<String, ExpectedLoad> expect,
    int loadCount, [
    FittingNames names = FittingNames.none,
  ]) => [
    for (final MapEntry(:key, :value) in expect.entries)
      AppStrings.shouldBe(load(key, loadCount, names), expected(value)),
  ].join(' ');

  /// Why a step failed, in one line.
  static String failure({
    required int index,
    required SimResult result,
    required bool unsafe,
    required List<String> wrongLoads,
    required int loadCount,
    FittingNames names = FittingNames.none,
  }) {
    if (result.mcbTripped) {
      return index == 0 ? AppStrings.trippedAtStart : AppStrings.tripped;
    }
    if (unsafe) return AppStrings.switchOnNeutral;
    return [
      for (final id in wrongLoads)
        AppStrings.stayed(
          load(id, loadCount, names),
          actual(result.loads[id] ?? LoadState.off),
        ),
    ].join(' ');
  }
}
