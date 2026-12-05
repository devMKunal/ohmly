import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_strings.dart';

/// Words for walk steps and replayed rows: what the walker does, what each
/// lamp should do and what it did. English placeholders until the ARB
/// files land, like [AppStrings].
abstract final class WalkWords {
  /// "The lamp" in a room with one load, else the load's id.
  static String load(String id, int loadCount) =>
      loadCount == 1 ? AppStrings.theLamp : id.toUpperCase();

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
  static String title(int index, String? flipped) =>
      '${index + 1}. ${flipped == null ? AppStrings.start : AppStrings.flipRow(flipped.toUpperCase())}';

  /// What the walker does at this step.
  static String action(String? flipped) => flipped == null
      ? AppStrings.walkComesIn(AppStrings.walker)
      : AppStrings.walkFlips(AppStrings.walker, flipped.toUpperCase());

  /// What the loads should do: "The lamp should be ON."
  static String expectation(Map<String, ExpectedLoad> expect, int loadCount) =>
      [
        for (final MapEntry(:key, :value) in expect.entries)
          AppStrings.shouldBe(load(key, loadCount), expected(value)),
      ].join(' ');

  /// Why a step failed, in one line.
  static String failure({
    required int index,
    required SimResult result,
    required bool unsafe,
    required List<String> wrongLoads,
    required int loadCount,
  }) {
    if (result.mcbTripped) {
      return index == 0 ? AppStrings.trippedAtStart : AppStrings.tripped;
    }
    if (unsafe) return AppStrings.switchOnNeutral;
    return [
      for (final id in wrongLoads)
        AppStrings.stayed(
          load(id, loadCount),
          actual(result.loads[id] ?? LoadState.off),
        ),
    ].join(' ');
  }

  /// Short result for the row's end: "Lamp ON", or "MCB tripped".
  static String outcome(SimResult result, int loadCount) {
    if (result.mcbTripped) return AppStrings.mcbShort;
    return [
      for (final MapEntry(:key, :value) in result.loads.entries)
        '${loadCount == 1 ? AppStrings.lamp : key.toUpperCase()} ${actual(value)}',
    ].join(', ');
  }
}
