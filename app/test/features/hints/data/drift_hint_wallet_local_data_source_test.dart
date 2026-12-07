import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/db/app_database.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/core/time/local_day.dart';
import 'package:ohmly/features/hints/data/datasources/drift_hint_wallet_local_data_source.dart';
import 'package:ohmly/features/hints/data/models/hint_wallet_model.dart';
import 'package:ohmly/features/hints/domain/entities/hint_wallet.dart';

void main() {
  late AppDatabase db;
  late DriftHintWalletLocalDataSource source;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    source = DriftHintWalletLocalDataSource(db);
  });

  tearDown(() => db.close());

  test('no wallet before the first save', () async {
    expect(await source.read(), isNull);
  });

  test('keeps one row and reads back the same wallet', () async {
    const wallet = HintWallet(
      free: 2,
      bonus: 1,
      refillDay: LocalDay(20000),
      streakDays: 4,
      lastPlayedDay: LocalDay(19999),
    );
    await source.write(HintWalletModel.fromEntity(wallet));
    await source.write(HintWalletModel.fromEntity(wallet));
    expect((await source.read())?.toEntity(), wallet);
    expect(await db.select(db.hintWalletTable).get(), hasLength(1));
  });

  test('a wallet that never played keeps a null day', () async {
    final wallet = HintWallet.fresh(const LocalDay(20000));
    await source.write(HintWalletModel.fromEntity(wallet));
    expect((await source.read())?.toEntity(), wallet);
  });

  test('a broken table becomes StorageException', () async {
    await db.customStatement('DROP TABLE hint_wallet');
    expect(source.read, throwsA(isA<StorageException>()));
  });
}
