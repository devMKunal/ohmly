import '../models/hint_wallet_model.dart';

/// The hint wallet row on this device. May throw `StorageException`.
abstract interface class HintWalletLocalDataSource {
  /// The saved wallet, or null before the first save.
  Future<HintWalletModel?> read();

  Future<void> write(HintWalletModel wallet);
}
