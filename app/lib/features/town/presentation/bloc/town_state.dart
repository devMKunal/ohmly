import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/town.dart';

sealed class TownState extends Equatable {
  const TownState();

  @override
  List<Object?> get props => [];
}

final class TownLoading extends TownState {
  const TownLoading();
}

final class TownReady extends TownState {
  const TownReady(this.town);

  final Town town;

  @override
  List<Object?> get props => [town];
}

final class TownFailed extends TownState {
  const TownFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
