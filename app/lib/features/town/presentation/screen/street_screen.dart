import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/street_cubit.dart';
import '../widgets/street_view.dart';

/// Route entry for a chapter's street: creates the cubit; [StreetView]
/// renders it. [arriving] names a level whose bulbs fly into its home.
class StreetScreen extends StatelessWidget {
  const StreetScreen({super.key, required this.chapter, this.arriving});

  final int chapter;
  final String? arriving;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StreetCubit>()..load(chapter, arriving: arriving),
      child: Scaffold(
        backgroundColor: TownColors.night,
        body: StreetView(chapter: chapter),
      ),
    );
  }
}
