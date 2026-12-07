import '../../../../core/error/result.dart';
import '../entities/hint_wallet.dart';
import '../repositories/hint_wallet_repository.dart';
import 'load_hint_tokens.dart';

/// Takes one hint token for a Hint that is about to place a wire. Ok(null)
/// means no token was left, and nothing changed.
class SpendHintToken {
  const SpendHintToken(this._load, this._repository);

  final LoadHintTokens _load;
  final HintWalletRepository _repository;

  Future<Result<HintWallet?>> call() async {
    switch (await _load()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final wallet):
        final spent = wallet.spend();
        if (spent == null) return const Ok(null);
        return switch (await _repository.save(spent)) {
          Err(:final failure) => Err(failure),
          Ok() => Ok(spent),
        };
    }
  }
}
