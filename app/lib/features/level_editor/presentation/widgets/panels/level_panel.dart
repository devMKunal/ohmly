import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/editor_strings.dart';
import '../../bloc/level_editor_bloc.dart';
import '../../bloc/level_editor_event.dart';
import '../../bloc/level_editor_state.dart';

/// Id, title, par and the switch-on-neutral rule; the scene art; the
/// given wires.
class LevelPanel extends StatefulWidget {
  const LevelPanel({super.key, required this.state});

  final EditorEditing state;

  @override
  State<LevelPanel> createState() => _LevelPanelState();
}

class _LevelPanelState extends State<LevelPanel> {
  late final _id = TextEditingController(text: widget.state.level.id);
  late final _title = TextEditingController(text: widget.state.level.title);
  late int _par = widget.state.level.par;
  late SafetyRule _safety = widget.state.level.safety;
  TerminalRef? _from;
  TerminalRef? _to;

  @override
  void didUpdateWidget(LevelPanel old) {
    super.didUpdateWidget(old);
    final level = widget.state.level;
    // Follow changes made elsewhere (Undo, "Use par").
    if (old.state.level.id != level.id) _id.text = level.id;
    if (old.state.level.title != level.title) _title.text = level.title;
    if (old.state.level.par != level.par) _par = level.par;
    if (old.state.level.safety != level.safety) _safety = level.safety;
  }

  @override
  void dispose() {
    _id.dispose();
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    final level = widget.state.level;
    final screws = [for (final f in level.fittings) ...f.terminalRefs];
    final scenes = widget.state.scenes;
    final scene = scenes.where((s) => s == level.scene).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const ValueKey('level-id'),
          controller: _id,
          decoration: const InputDecoration(labelText: EditorStrings.id),
        ),
        TextField(
          key: const ValueKey('level-title'),
          controller: _title,
          decoration: const InputDecoration(
            labelText: EditorStrings.levelTitle,
          ),
        ),
        Row(
          children: [
            const Text(EditorStrings.par),
            TextButton(
              onPressed: _par > 0 ? () => setState(() => _par--) : null,
              child: const Text('−'),
            ),
            Text('$_par'),
            TextButton(
              onPressed: () => setState(() => _par++),
              child: const Text('+'),
            ),
          ],
        ),
        Row(
          children: [
            const Text(EditorStrings.switchOnNeutral),
            const SizedBox(width: AppSizes.gutter / 2),
            SegmentedButton<SafetyRule>(
              segments: [
                for (final r in SafetyRule.values)
                  ButtonSegment(value: r, label: Text(r.name)),
              ],
              selected: {_safety},
              onSelectionChanged: (r) => setState(() => _safety = r.single),
            ),
          ],
        ),
        TextButton(
          key: const ValueKey('level-apply'),
          onPressed: () => bloc.add(
            EditRequested(
              SetLevelInfo(
                id: _id.text.trim(),
                title: _title.text,
                par: _par,
                safety: _safety,
              ),
            ),
          ),
          child: const Text(EditorStrings.apply),
        ),
        const Divider(),
        DropdownButton<SceneRef?>(
          hint: const Text(EditorStrings.scene),
          value: scene,
          items: [
            const DropdownMenuItem(child: Text(EditorStrings.noScene)),
            for (final s in scenes)
              DropdownMenuItem(value: s, child: Text(s.art)),
          ],
          onChanged: (s) => bloc.add(EditRequested(SetScene(s))),
        ),
        const Divider(),
        Text(
          EditorStrings.givenWires,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final w in level.given.given)
          Row(
            children: [
              Expanded(child: Text('$w')),
              TextButton(
                onPressed: () => bloc.add(EditRequested(RemoveGivenWire(w))),
                child: const Text(EditorStrings.delete),
              ),
            ],
          ),
        Wrap(
          spacing: AppSizes.gutter / 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (end, value) in [(0, _from), (1, _to)])
              DropdownButton<TerminalRef>(
                value: screws.contains(value) ? value : null,
                hint: const Text('—'),
                items: [
                  for (final t in screws)
                    DropdownMenuItem(value: t, child: Text('$t')),
                ],
                onChanged: (t) =>
                    setState(() => end == 0 ? _from = t : _to = t),
              ),
            TextButton(
              onPressed: switch ((_from, _to)) {
                (final a?, final b?) when a != b => () => bloc.add(
                  EditRequested(AddGivenWire(Wire(a, b))),
                ),
                _ => null,
              },
              child: const Text(EditorStrings.addWire),
            ),
          ],
        ),
      ],
    );
  }
}
