import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/time/local_day.dart';

/// The player's hint tokens (design doc, Monetization: "3 per day + streak
/// bonuses"). Offline: everything counts by the phone's local day.
///
/// - Free tokens top up to [GameRules.freeHintsPerDay] on the first open
///   of a new day; unused ones do not pile up.
/// - Every [GameRules.streakDaysPerBonus] days in a row with a passed
///   Walk · Test add [GameRules.streakBonusTokens] bonus tokens, kept
///   across days up to [GameRules.maxBonusTokens].
/// - A Hint spends a free token first, then a bonus one.
///
/// Days only move forward: if the phone's date is set back, nothing
/// refills and no streak day counts until the date passes the last one
/// seen, so changing the clock never farms tokens.
class HintWallet extends Equatable {
  const HintWallet({
    required this.free,
    required this.bonus,
    required this.refillDay,
    this.streakDays = 0,
    this.lastPlayedDay,
  });

  /// A first open on [today]: a full day of free tokens, no streak.
  factory HintWallet.fresh(LocalDay today) =>
      HintWallet(free: GameRules.freeHintsPerDay, bonus: 0, refillDay: today);

  final int free;
  final int bonus;
  final LocalDay refillDay;
  final int streakDays;
  final LocalDay? lastPlayedDay;

  int get total => free + bonus;

  /// Free tokens topped up if [today] is a new day.
  HintWallet refilledFor(LocalDay today) => today.isAfter(refillDay)
      ? _copy(free: GameRules.freeHintsPerDay, refillDay: today)
      : this;

  /// One token fewer, or null with none left.
  HintWallet? spend() => free > 0
      ? _copy(free: free - 1)
      : bonus > 0
      ? _copy(bonus: bonus - 1)
      : null;

  /// A Walk · Test passed on [today]: extends the streak (or starts a new
  /// one after a missed day) and pays the streak bonus when it is due.
  StreakUpdate playedOn(LocalDay today) {
    final last = lastPlayedDay;
    if (last != null && !today.isAfter(last)) return StreakUpdate(this, 0);
    final streak = last != null && today == last.next ? streakDays + 1 : 1;
    final due = streak % GameRules.streakDaysPerBonus == 0;
    final earned = due
        ? math.max(
            0,
            math.min(
              GameRules.streakBonusTokens,
              GameRules.maxBonusTokens - bonus,
            ),
          )
        : 0;
    return StreakUpdate(
      _copy(bonus: bonus + earned, streakDays: streak, lastPlayedDay: today),
      earned,
    );
  }

  /// The streak as the player sees it on [today]: zero once a whole day
  /// has been missed.
  int streakOn(LocalDay today) => switch (lastPlayedDay) {
    final last? when today == last || today == last.next => streakDays,
    _ => 0,
  };

  HintWallet _copy({
    int? free,
    int? bonus,
    LocalDay? refillDay,
    int? streakDays,
    LocalDay? lastPlayedDay,
  }) => HintWallet(
    free: free ?? this.free,
    bonus: bonus ?? this.bonus,
    refillDay: refillDay ?? this.refillDay,
    streakDays: streakDays ?? this.streakDays,
    lastPlayedDay: lastPlayedDay ?? this.lastPlayedDay,
  );

  @override
  List<Object?> get props => [
    free,
    bonus,
    refillDay,
    streakDays,
    lastPlayedDay,
  ];
}

/// A wallet after a played day, and how many bonus tokens that day earned.
class StreakUpdate extends Equatable {
  const StreakUpdate(this.wallet, this.earned);

  final HintWallet wallet;
  final int earned;

  @override
  List<Object?> get props => [wallet, earned];
}
