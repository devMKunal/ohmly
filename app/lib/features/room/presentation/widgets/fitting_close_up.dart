import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/fitting_names.dart';
import 'brass_screw.dart';
import 'close_up/back_box_layout.dart';
import 'close_up/back_box_painter.dart';
import 'close_up/fitting_symbol_painter.dart';
import 'close_up/tick_badge.dart';

/// The open fitting (design canvas "WireA2Zoom"): a header with how many
/// screws have a wire, a checklist of every screw, then the back box with
/// big brass screws in their terminal blocks, the wires landed on them and
/// the fitting's circuit symbol. Tap a screw to pick it.
class FittingCloseUp extends StatelessWidget {
  const FittingCloseUp({
    super.key,
    required this.fitting,
    required this.wiring,
    required this.held,
    required this.onScrew,
    required this.onClose,
    this.roles = const {},
    this.thumbnail,
    this.names = FittingNames.none,
  });

  final Fitting fitting;
  final Wiring wiring;
  final TerminalRef? held;
  final ValueChanged<TerminalRef> onScrew;
  final VoidCallback onClose;

  /// Phase or neutral per wire (from the room); missing = phase.
  final Map<Wire, WireRole> roles;

  /// Where the fitting is in the room, shown beside the checklist.
  final Widget? thumbnail;

  /// What the player reads for the far end of each wire.
  final FittingNames names;

  List<TerminalRef> get _screws => fitting.terminalRefs.toList();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final screws = _screws;
    final landed = wiring.landedCount(screws);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.gutter * 0.75,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppStrings.inside} ${fitting.label.toUpperCase()}',
                    style: text.titleLarge,
                  ),
                  Text(
                    AppStrings.kindNames[fitting.kind.id] ?? fitting.kind.id,
                    style: text.bodySmall?.copyWith(color: CloseUpColors.muted),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$landed / ${screws.length}', style: text.titleLarge),
                Text(
                  AppStrings.wiresLanded,
                  style: text.labelSmall?.copyWith(color: CloseUpColors.muted),
                ),
              ],
            ),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: ScrewColors.panel,
            borderRadius: BorderRadius.circular(AppSizes.radius * 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.gutter / 2),
            child: Row(
              spacing: AppSizes.gutter * 0.75,
              children: [
                ?thumbnail,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSizes.gutter / 4,
                    children: [
                      for (final t in screws) _ChecklistRow(_checkLine(t)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        AspectRatio(
          aspectRatio: BackBoxLayout.size.aspectRatio,
          child: LayoutBuilder(
            builder: (context, box) =>
                _box(context, box.maxWidth / BackBoxLayout.size.width),
          ),
        ),
        FilledButton(
          onPressed: onClose,
          child: const Text(AppStrings.closeBox),
        ),
      ],
    );
  }

  String _roleName(Wire w) =>
      roles[w] == WireRole.neutral ? AppStrings.neutral : AppStrings.phase;

  /// "Phase · s1.A"; the checklist adds "(hint wire, locked)" to a
  /// hint's wire.
  String _wireLabel(Wire w, TerminalRef t, {bool markLocked = false}) => [
    '${_roleName(w)} · ${names.screw(w.other(t))}',
    if (markLocked && wiring.locked.contains(w)) ' (${AppStrings.hintLocked})',
  ].join();

  ({bool done, String text}) _checkLine(TerminalRef t) {
    final ends = wiring.at(t).toList();
    if (ends.isEmpty) {
      return (done: false, text: '${t.terminal}: ${AppStrings.noWireYet}');
    }
    return (
      done: true,
      text:
          '${t.terminal} · '
          '${ends.map((w) => _wireLabel(w, t, markLocked: true)).join(', ')}',
    );
  }

  Widget _box(BuildContext context, double k) {
    final text = Theme.of(context).textTheme;
    final screws = _screws;
    final centres = BackBoxLayout.screws(screws.length);
    final landed = <LandedWire>[];
    final labels = <(Offset, String)>[];
    for (var i = 0; i < screws.length; i++) {
      for (final w in wiring.at(screws[i])) {
        landed.add((screw: i, role: roles[w] ?? WireRole.phase));
        labels.add((centres[i], _wireLabel(w, screws[i])));
      }
    }
    final carrying = held != null && held!.fittingId != fitting.id;
    final blockW = BackBoxLayout.blockWidth(screws.length);
    final chipStyle = text.labelMedium?.copyWith(
      color: CloseUpColors.chipText,
      fontWeight: FontWeight.w700,
    );

    Positioned at(Offset centre, Size size, Widget child) => Positioned(
      left: (centre.dx - size.width / 2) * k,
      top: (centre.dy - size.height / 2) * k,
      width: size.width * k,
      height: size.height * k,
      child: child,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: BackBoxPainter(
              screwCount: screws.length,
              wires: landed,
              isSwitch: fitting.kind.isSwitch,
              carrying: carrying,
            ),
          ),
        ),
        for (var i = 0; i < screws.length; i++) ...[
          if (screws[i] == held)
            at(
              centres[i],
              const Size.square(BackBoxLayout.heldGlow * 2),
              const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CloseUpColors.heldGlow,
                ),
              ),
            ),
          at(
            centres[i],
            Size(blockW, BackBoxLayout.block.height),
            DecoratedBox(
              decoration: BoxDecoration(
                color: CloseUpColors.block,
                borderRadius: BorderRadius.all(BackBoxLayout.blockRadius * k),
                border: Border.all(
                  color: CloseUpColors.blockEdge,
                  width: 2.5 * k,
                ),
              ),
            ),
          ),
          at(
            centres[i],
            Size(blockW, BackBoxLayout.block.height),
            BrassScrew(
              label: screws[i].toString(),
              held: screws[i] == held,
              onTap: () => onScrew(screws[i]),
            ),
          ),
          at(
            Offset(
              centres[i].dx,
              BackBoxLayout.labelTop + BackBoxLayout.label.height / 2,
            ),
            BackBoxLayout.label,
            DecoratedBox(
              decoration: BoxDecoration(
                color: CloseUpColors.chip,
                borderRadius: BorderRadius.circular(7 * k),
              ),
              child: Center(
                child: FittedBox(
                  child: Text(screws[i].terminal, style: chipStyle),
                ),
              ),
            ),
          ),
          if (wiring.at(screws[i]).isNotEmpty)
            at(
              centres[i] + BackBoxLayout.tick,
              const Size.square(BackBoxLayout.tickRadius * 2),
              const TickBadge(),
            ),
        ],
        for (var j = 0; j < labels.length; j++)
          _wireChip(labels[j], j, landed.length, k, chipStyle),
        Positioned(
          left: BackBoxLayout.symbolStrip.left * k,
          top: BackBoxLayout.symbolStrip.top * k,
          width: BackBoxLayout.symbolStrip.width * k,
          height: BackBoxLayout.symbolStrip.height * k,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: CloseUpColors.symbolStrip,
              borderRadius: BorderRadius.circular(9 * k),
            ),
            child: Row(
              children: [
                SizedBox(
                  width:
                      (BackBoxLayout.symbolTextLeft -
                          BackBoxLayout.symbolStrip.left) *
                      k,
                  child: Padding(
                    padding: EdgeInsets.all(4 * k),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: FittingSymbolPainter(
                        kind: fitting.kind,
                        textStyle: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: CloseUpColors.symbolInk,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    AppStrings.kindConventions[fitting.kind.id] ?? '',
                    style: text.bodySmall?.copyWith(
                      color: CloseUpColors.symbolInk,
                      fontWeight: FontWeight.w600,
                      fontSize:
                          (text.bodySmall?.fontSize ?? 12) * (k < 1 ? k : 1),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// A wire's name chip, placed along its run from the entry, staggered so
  /// neighbours do not overlap.
  Widget _wireChip(
    (Offset, String) label,
    int index,
    int total,
    double k,
    TextStyle? style,
  ) {
    final from =
        BackBoxLayout.entry +
        Offset((index - (total - 1) / 2) * BackBoxLayout.entrySpread, 2);
    final metric = BackBoxPainter.wirePath(
      from,
      label.$1,
    ).computeMetrics().first;
    final t = 0.3 + (index % 3) * 0.15;
    final p = metric.getTangentForOffset(metric.length * t)!.position;
    return Positioned(
      left: (p.dx - 50).clamp(14, BackBoxLayout.size.width - 114) * k,
      top: (p.dy - 12) * k,
      width: 100 * k,
      height: 24 * k,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: CloseUpColors.chip,
            borderRadius: BorderRadius.circular(7 * k),
          ),
          child: Center(
            child: FittedBox(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4 * k),
                child: Text(label.$2, style: style),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow(this.line);

  final ({bool done, String text}) line;

  @override
  Widget build(BuildContext context) {
    final color = line.done ? OhmlyColors.paper : OhmlyColors.lamp;
    return Row(
      spacing: AppSizes.gutter / 3,
      children: [
        SizedBox.square(
          dimension: AppSizes.checkBadge,
          child: line.done
              ? const TickBadge(rim: false)
              : DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                ),
        ),
        Expanded(
          child: Text(
            line.text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
