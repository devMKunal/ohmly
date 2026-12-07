import '../../../../core/error/result.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/local_day.dart';
import '../entities/hint_wallet.dart';
import '../repositories/hint_wallet_repository.dart';
import 'load_hint_tokens.dart';

/// Counts today towards the streak once the player passes a Walk · Test
/// (design doc, Engagement: "play on consecutive days to earn bonus hint
/// tokens"), paying the bonus when it is due.
class RecordPlayDay {
  const RecordPlayDay(this._load, this._repository, this._clock);

  final LoadHintTokens _load;
  final HintWalletRepository _repository;
  final Clock _clock;

  Future<Result<StreakUpdate>> call() async {
    switch (await _load()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final wallet):
        final update = wallet.playedOn(LocalDay.of(_clock.now()));
        if (update.wallet == wallet) return Ok(update);
        return switch (await _repository.save(update.wallet)) {
          Err(:final failure) => Err(failure),
          Ok() => Ok(update),
        };
    }
  }
}
