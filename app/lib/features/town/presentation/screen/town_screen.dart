import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/town_cubit.dart';
import '../widgets/reload_on_return.dart';
import '../widgets/town_view.dart';

/// Home: creates the town cubit and reloads it whenever the player comes
/// back to the town; [TownView] renders it.
class TownScreen extends StatelessWidget {
  const TownScreen({super.key, this.revealing});

  /// A chapter whose area a finale just opened: the town shows it lighting
  /// up, with a card to start it.
  final int? revealing;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TownCubit>()..load(),
      child: Scaffold(
        backgroundColor: TownColors.night,
        body: Builder(
          builder: (context) => ReloadOnReturn(
            observer: getIt<RouteObserver<ModalRoute<void>>>(),
            onReturn: context.read<TownCubit>().load,
            child: TownView(revealing: revealing),
          ),
        ),
      ),
    );
  }
}
