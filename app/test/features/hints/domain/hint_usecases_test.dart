import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/core/time/local_day.dart';
import 'package:ohmly/features/hints/data/models/hint_wallet_model.dart';
import 'package:ohmly/features/hints/data/repositories/hint_wallet_repository_impl.dart';
import 'package:ohmly/features/hints/domain/usecases/load_hint_tokens.dart';
import 'package:ohmly/features/hints/domain/usecases/record_play_day.dart';
import 'package:ohmly/features/hints/domain/usecases/spend_hint_token.dart';

import '../../../helpers/fakes.dart';

class _BrokenWallet extends InMemoryHintWalletSource {
  @override
  Future<HintWalletModel?> read() async =>
      throw const StorageException('locked');
}

void main() {
  late InMemoryHintWalletSource source;
  late FixedClock clock;
  late LoadHintTokens load;
  late SpendHintToken spend;
  late RecordPlayDay played;

  int today() => LocalDay.of(clock.now()).index;

  void build(InMemoryHintWalletSource s) {
    source = s;
    final repo = HintWalletRepositoryImpl(s, RecordingErrorReporter());
    load = LoadHintTokens(repo, clock);
    spend = SpendHintToken(load, repo);
    played = RecordPlayDay(load, repo, clock);
  }

  setUp(() {
    clock = FixedClock(DateTime(2026, 12, 7, 9));
    build(InMemoryHintWalletSource());
  });

  test('the first load saves a fresh wallet for today', () async {
    final wallet = okValue(await load());
    expect(wallet.total, GameRules.freeHintsPerDay);
    expect(source.saved?.refillDay, today());
  });

  test('loading again the same day changes nothing', () async {
    okValue(await spend());
    final wallet = okValue(await load());
    expect(wallet.free, GameRules.freeHintsPerDay - 1);
  });

  test('the next morning tops the free tokens up', () async {
    okValue(await spend());
    clock.time = DateTime(2026, 12, 8, 7);
    expect(okValue(await load()).free, GameRules.freeHintsPerDay);
  });

  test('spending with none left is Ok(null) and saves nothing', () async {
    source.saved = HintWalletModel(
      freeTokens: 0,
      bonusTokens: 0,
      refillDay: today(),
      streakDays: 0,
    );
    expect(okValue(await spend()), isNull);
    expect(source.saved?.freeTokens, 0);
  });

  test('three days in a row of passes earn a bonus token', () async {
    for (var d = 7; d <= 9; d++) {
      clock.time = DateTime(2026, 12, d, 18);
      final update = okValue(await played());
      expect(update.earned, d == 9 ? GameRules.streakBonusTokens : 0);
    }
    expect(source.saved?.bonusTokens, GameRules.streakBonusTokens);
    expect(source.saved?.streakDays, 3);
  });

  test('a storage error becomes a StorageFailure everywhere', () async {
    build(_BrokenWallet());
    for (final r in [await load(), await spend(), await played()]) {
      r.when(
        ok: (_) => fail('expected Err'),
        err: (f) => expect(f, isA<StorageFailure>()),
      );
    }
  });

  test('Result type stays Ok for a fresh wallet', () async {
    expect(await load(), isA<Ok<Object?>>());
  });
}
