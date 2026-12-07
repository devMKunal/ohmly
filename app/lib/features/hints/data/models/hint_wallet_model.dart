import '../../../../core/db/app_database.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/hint_wallet.dart';

/// The `hint_wallet` row as stored, and its [HintWallet].
class HintWalletModel {
  const HintWalletModel({
    required this.freeTokens,
    required this.bonusTokens,
    required this.refillDay,
    required this.streakDays,
    this.lastPlayedDay,
  });

  factory HintWalletModel.fromRow(HintWalletRow row) => HintWalletModel(
    freeTokens: row.freeTokens,
    bonusTokens: row.bonusTokens,
    refillDay: row.refillDay,
    streakDays: row.streakDays,
    lastPlayedDay: row.lastPlayedDay,
  );

  factory HintWalletModel.fromEntity(HintWallet wallet) => HintWalletModel(
    freeTokens: wallet.free,
    bonusTokens: wallet.bonus,
    refillDay: wallet.refillDay.index,
    streakDays: wallet.streakDays,
    lastPlayedDay: wallet.lastPlayedDay?.index,
  );

  final int freeTokens;
  final int bonusTokens;

  /// Local days since 1 Jan 1970 (see `LocalDay`).
  final int refillDay;
  final int streakDays;
  final int? lastPlayedDay;

  HintWallet toEntity() => HintWallet(
    free: freeTokens,
    bonus: bonusTokens,
    refillDay: LocalDay(refillDay),
    streakDays: streakDays,
    lastPlayedDay: switch (lastPlayedDay) {
      null => null,
      final day => LocalDay(day),
    },
  );
}
