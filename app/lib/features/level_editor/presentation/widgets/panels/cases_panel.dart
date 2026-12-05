import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/editor_strings.dart';
import '../../bloc/level_editor_bloc.dart';
import '../../bloc/level_editor_event.dart';
import '../../bloc/level_editor_state.dart';

/// The Walk · Test rules: toggles (multi-way switching) and cases (switch
/// positions and what each load must do), each with an add form.
class CasesPanel extends StatefulWidget {
  const CasesPanel({super.key, required this.state});

  final EditorEditing state;

  @override
  State<CasesPanel> createState() => _CasesPanelState();
}

class _CasesPanelState extends State<CasesPanel> {
  String? _toggleLoad;
  final _toggleSwitches = <String>{};
  final _positions = <String, int>{};
  final _expect = <String, ExpectedLoad>{};

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    final level = widget.state.level;
    final switches = [
      for (final f in level.fittings)
        if (f.kind.isSwitch) f,
    ];
    final loads = [
      for (final f in level.fittings)
        if (f.kind.load != null) f.id,
    ];
    final load = loads.contains(_toggleLoad) ? _toggleLoad : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          EditorStrings.toggles,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final (i, t) in level.toggles.indexed)
          _row(
            EditorStrings.toggleRow(t.load, t.switches),
            () => bloc.add(EditRequested(RemoveToggle(i))),
          ),
        Wrap(
          spacing: AppSizes.gutter / 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DropdownButton<String>(
              key: const ValueKey('toggle-load'),
              hint: const Text(EditorStrings.load),
              value: load,
              items: [
                for (final id in loads)
                  DropdownMenuItem(value: id, child: Text(id)),
              ],
              onChanged: (id) => setState(() => _toggleLoad = id),
            ),
            for (final s in switches)
              FilterChip(
                key: ValueKey('toggle-${s.id}'),
                label: Text(s.id),
                selected: _toggleSwitches.contains(s.id),
                onSelected: (on) => setState(
                  () => on
                      ? _toggleSwitches.add(s.id)
                      : _toggleSwitches.remove(s.id),
                ),
              ),
            TextButton(
              onPressed: load == null
                  ? null
                  : () => bloc.add(
                      EditRequested(
                        AddToggle(load, [
                          for (final s in switches)
                            if (_toggleSwitches.contains(s.id)) s.id,
                        ]),
                      ),
                    ),
              child: const Text(EditorStrings.addToggle),
            ),
          ],
        ),
        const Divider(),
        Text(
          EditorStrings.cases,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final (i, s) in level.scenarios.indexed)
          _row(
            EditorStrings.caseRow(
              s.switches,
              s.expect.map((k, v) => MapEntry(k, v.name)),
            ),
            () => bloc.add(EditRequested(RemoveScenario(i))),
          ),
        Wrap(
          spacing: AppSizes.gutter / 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final s in switches)
              DropdownButton<int?>(
                key: ValueKey('case-${s.id}'),
                hint: Text(s.id),
                value: _positions[s.id],
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text('${s.id} ${EditorStrings.any}'),
                  ),
                  for (var p = 0; p < s.kind.stateCount; p++)
                    DropdownMenuItem(value: p, child: Text('${s.id}=$p')),
                ],
                onChanged: (p) => setState(
                  () => p == null
                      ? _positions.remove(s.id)
                      : _positions[s.id] = p,
                ),
              ),
            for (final id in loads)
              DropdownButton<ExpectedLoad?>(
                key: ValueKey('expect-$id'),
                hint: Text(id),
                value: _expect[id],
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text('$id ${EditorStrings.any}'),
                  ),
                  for (final e in ExpectedLoad.values)
                    DropdownMenuItem(value: e, child: Text('$id ${e.name}')),
                ],
                onChanged: (e) => setState(
                  () => e == null ? _expect.remove(id) : _expect[id] = e,
                ),
              ),
            TextButton(
              onPressed: () => bloc.add(
                EditRequested(
                  AddScenario(
                    Scenario(switches: {..._positions}, expect: {..._expect}),
                  ),
                ),
              ),
              child: const Text(EditorStrings.addCase),
            ),
          ],
        ),
      ],
    );
  }

  Widget _row(String text, VoidCallback onDelete) => Row(
    children: [
      Expanded(child: Text(text)),
      TextButton(onPressed: onDelete, child: const Text(EditorStrings.delete)),
    ],
  );
}
