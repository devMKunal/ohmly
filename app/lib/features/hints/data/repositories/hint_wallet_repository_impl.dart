import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/hint_wallet.dart';
import '../../domain/repositories/hint_wallet_repository.dart';
import '../datasources/hint_wallet_local_data_source.dart';
import '../models/hint_wallet_model.dart';

class HintWalletRepositoryImpl implements HintWalletRepository {
  const HintWalletRepositoryImpl(this._source, this._reporter);

  final HintWalletLocalDataSource _source;
  final ErrorReporter _reporter;

  @override
  Future<Result<HintWallet?>> load() => guard(
    () async => (await _source.read())?.toEntity(),
    reporter: _reporter,
  );

  @override
  Future<Result<void>> save(HintWallet wallet) => guard(
    () => _source.write(HintWalletModel.fromEntity(wallet)),
    reporter: _reporter,
  );
}
