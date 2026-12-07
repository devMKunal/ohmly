import '../../../../core/error/result.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/local_day.dart';
import '../entities/hint_wallet.dart';
import '../repositories/hint_wallet_repository.dart';

/// Today's hint tokens: tops up the free ones on a new local day and keeps
/// the result, so the top-up happens once a day.
class LoadHintTokens {
  const LoadHintTokens(this._repository, this._clock);

  final HintWalletRepository _repository;
  final Clock _clock;

  Future<Result<HintWallet>> call() async {
    final today = LocalDay.of(_clock.now());
    switch (await _repository.load()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final saved):
        final wallet = (saved ?? HintWallet.fresh(today)).refilledFor(today);
        if (wallet == saved) return Ok(wallet);
        return switch (await _repository.save(wallet)) {
          Err(:final failure) => Err(failure),
          Ok() => Ok(wallet),
        };
    }
  }
}
