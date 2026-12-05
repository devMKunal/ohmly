import 'package:ohmly_domain/ohmly_domain.dart';

import '../../domain/entities/editor_tool.dart';

sealed class LevelEditorEvent {
  const LevelEditorEvent();
}

/// Shows the start page: bundled levels and scene art.
final class EditorStarted extends LevelEditorEvent {
  const EditorStarted();
}

final class LevelOpened extends LevelEditorEvent {
  const LevelOpened(this.levelId);

  final String levelId;
}

/// A new empty level on [scene], or on a plain grid when null.
final class NewLevelRequested extends LevelEditorEvent {
  const NewLevelRequested(this.scene);

  final SceneRef? scene;
}

final class ToolSelected extends LevelEditorEvent {
  const ToolSelected(this.tool);

  final EditorTool tool;
}

/// The fitting kind a tap places.
final class KindSelected extends LevelEditorEvent {
  const KindSelected(this.kind);

  final FittingKind kind;
}

/// The switch the next walk point flips, or null for a plain point.
final class WalkFlipSelected extends LevelEditorEvent {
  const WalkFlipSelected(this.switchId);

  final String? switchId;
}

/// A tap on the canvas at [at] (scene metres); [reach] is the pick radius
/// in metres at the current zoom.
final class CanvasTapped extends LevelEditorEvent {
  const CanvasTapped(this.at, this.reach);

  final LanePoint at;
  final double reach;
}

final class DragStarted extends LevelEditorEvent {
  const DragStarted(this.at, this.reach);

  final LanePoint at;
  final double reach;
}

final class DragMoved extends LevelEditorEvent {
  const DragMoved(this.at);

  final LanePoint at;
}

final class DragEnded extends LevelEditorEvent {
  const DragEnded();
}

/// A change from a panel (delete, tracks, cases, level info, ...).
final class EditRequested extends LevelEditorEvent {
  const EditRequested(this.edit);

  final LevelEdit edit;
}

/// Drops the selection and stops a lane chain.
final class SelectionCleared extends LevelEditorEvent {
  const SelectionCleared();
}

final class UndoPressed extends LevelEditorEvent {
  const UndoPressed();
}

final class CheckPressed extends LevelEditorEvent {
  const CheckPressed();
}

/// Sets the level's par to the solver's.
final class SolverParAccepted extends LevelEditorEvent {
  const SolverParAccepted();
}

final class ExportPressed extends LevelEditorEvent {
  const ExportPressed();
}

final class ExportClosed extends LevelEditorEvent {
  const ExportClosed();
}
