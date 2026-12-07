import 'package:get_it/get_it.dart';

import 'data/datasources/drift_hint_wallet_local_data_source.dart';
import 'data/datasources/hint_wallet_local_data_source.dart';
import 'data/repositories/hint_wallet_repository_impl.dart';
import 'domain/repositories/hint_wallet_repository.dart';
import 'domain/usecases/load_hint_tokens.dart';
import 'domain/usecases/record_play_day.dart';
import 'domain/usecases/spend_hint_token.dart';

/// Hint tokens: daily free ones and streak bonuses, kept on this device.
/// Needs the shared `AppDatabase`, `Clock` and `ErrorReporter`.
void registerHintsFeature(GetIt di) {
  di
    ..registerLazySingleton<HintWalletLocalDataSource>(
      () => DriftHintWalletLocalDataSource(di()),
    )
    ..registerLazySingleton<HintWalletRepository>(
      () => HintWalletRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton(() => LoadHintTokens(di(), di()))
    ..registerLazySingleton(() => SpendHintToken(di(), di()))
    ..registerLazySingleton(() => RecordPlayDay(di(), di(), di()));
}
