import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/load_chapter_finale.dart';
import 'chapter_finale_state.dart';

/// The chapter finale: the finished street and the next area to open.
class ChapterFinaleCubit extends Cubit<ChapterFinaleState> {
  ChapterFinaleCubit(this._loadFinale) : super(const ChapterFinaleLoading());

  final LoadChapterFinale _loadFinale;

  Future<void> load(int chapter) async {
    final finale = await _loadFinale(chapter);
    emit(finale.when(ok: ChapterFinaleReady.new, err: ChapterFinaleFailed.new));
  }
}
