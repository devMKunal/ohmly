import '../../../../core/error/result.dart';
import '../entities/hint_wallet.dart';

/// Where the hint tokens are kept: this device only, never synced.
abstract interface class HintWalletRepository {
  /// The saved wallet, or null before the first one is saved.
  Future<Result<HintWallet?>> load();

  Future<Result<void>> save(HintWallet wallet);
}
