import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/core/time/local_day.dart';
import 'package:ohmly/features/hints/domain/entities/hint_wallet.dart';

void main() {
  const day = LocalDay(20000);

  group('daily free tokens', () {
    test('a fresh wallet has a full day of free tokens', () {
      final w = HintWallet.fresh(day);
      expect(w.free, GameRules.freeHintsPerDay);
      expect(w.bonus, 0);
      expect(w.total, GameRules.freeHintsPerDay);
    });

    test('top up to the daily number on a new day; they do not pile up', () {
      final w = HintWallet(free: 1, bonus: 2, refillDay: day);
      expect(w.refilledFor(day), w);
      final next = w.refilledFor(day.next);
      expect(next.free, GameRules.freeHintsPerDay);
      expect(next.bonus, 2);
      expect(next.refillDay, day.next);
      expect(
        HintWallet(
          free: 3,
          bonus: 0,
          refillDay: day,
        ).refilledFor(day.next).free,
        GameRules.freeHintsPerDay,
      );
    });

    test('a clock set back never refills', () {
      final w = HintWallet(free: 0, bonus: 0, refillDay: day);
      expect(w.refilledFor(const LocalDay(19990)), w);
    });
  });

  group('spend', () {
    test('free tokens go first, then bonus ones, then none', () {
      var w = HintWallet(free: 1, bonus: 1, refillDay: day);
      w = w.spend()!;
      expect((w.free, w.bonus), (0, 1));
      w = w.spend()!;
      expect((w.free, w.bonus), (0, 0));
      expect(w.spend(), isNull);
    });
  });

  group('streak', () {
    HintWallet playDays(HintWallet w, Iterable<int> days) {
      var wallet = w;
      for (final d in days) {
        wallet = wallet.playedOn(LocalDay(d)).wallet;
      }
      return wallet;
    }

    final start = HintWallet(free: 0, bonus: 0, refillDay: day);

    test('days in a row earn the bonus on every streak day', () {
      var w = playDays(start, [20000, 20001]);
      expect(w.streakDays, 2);
      final third = w.playedOn(const LocalDay(20002));
      expect(third.earned, GameRules.streakBonusTokens);
      w = third.wallet;
      expect(w.bonus, GameRules.streakBonusTokens);
      expect(w.streakDays, GameRules.streakDaysPerBonus);
    });

    test('a second pass on the same day counts once', () {
      final w = playDays(start, [20000]);
      final again = w.playedOn(const LocalDay(20000));
      expect(again.wallet, w);
      expect(again.earned, 0);
    });

    test('a missed day starts a new streak', () {
      final w = playDays(start, [20000, 20001, 20003]);
      expect(w.streakDays, 1);
      expect(w.bonus, 0);
    });

    test('a clock set back earns nothing', () {
      final w = playDays(start, [20000, 20001]);
      expect(w.playedOn(const LocalDay(19000)).wallet, w);
    });

    test('bonus tokens stop at the cap', () {
      final full = HintWallet(
        free: 0,
        bonus: GameRules.maxBonusTokens,
        refillDay: day,
        streakDays: GameRules.streakDaysPerBonus - 1,
        lastPlayedDay: const LocalDay(19999),
      );
      final update = full.playedOn(day);
      expect(update.earned, 0);
      expect(update.wallet.bonus, GameRules.maxBonusTokens);
      expect(update.wallet.streakDays, GameRules.streakDaysPerBonus);
    });

    test('the streak shown drops to 0 after a whole missed day', () {
      final w = playDays(start, [20000, 20001]);
      expect(w.streakOn(const LocalDay(20001)), 2);
      expect(w.streakOn(const LocalDay(20002)), 2);
      expect(w.streakOn(const LocalDay(20003)), 0);
    });
  });
}
