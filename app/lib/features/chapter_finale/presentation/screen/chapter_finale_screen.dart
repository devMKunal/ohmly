import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/chapter_finale_cubit.dart';
import '../widgets/chapter_finale_view.dart';

/// Route entry for a chapter's finale: creates the cubit;
/// [ChapterFinaleView] renders it.
class ChapterFinaleScreen extends StatelessWidget {
  const ChapterFinaleScreen({super.key, required this.chapter});

  final int chapter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChapterFinaleCubit>()..load(chapter),
      child: const Scaffold(
        backgroundColor: StreetColors.skyTop,
        body: ChapterFinaleView(),
      ),
    );
  }
}
