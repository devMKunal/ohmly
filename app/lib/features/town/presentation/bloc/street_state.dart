import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/town.dart';

sealed class StreetState extends Equatable {
  const StreetState();

  @override
  List<Object?> get props => [];
}

final class StreetLoading extends StreetState {
  const StreetLoading();
}

final class StreetReady extends StreetState {
  const StreetReady(this.area, {this.arriving});

  final ChapterArea area;

  /// A level just passed: its bulbs fly into its home, then this clears.
  final String? arriving;

  @override
  List<Object?> get props => [area, arriving];
}

final class StreetFailed extends StreetState {
  const StreetFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
