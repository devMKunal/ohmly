import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/chapter_finale.dart';

sealed class ChapterFinaleState extends Equatable {
  const ChapterFinaleState();

  @override
  List<Object?> get props => [];
}

final class ChapterFinaleLoading extends ChapterFinaleState {
  const ChapterFinaleLoading();
}

final class ChapterFinaleReady extends ChapterFinaleState {
  const ChapterFinaleReady(this.finale);

  final ChapterFinale finale;

  @override
  List<Object?> get props => [finale];
}

final class ChapterFinaleFailed extends ChapterFinaleState {
  const ChapterFinaleFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
