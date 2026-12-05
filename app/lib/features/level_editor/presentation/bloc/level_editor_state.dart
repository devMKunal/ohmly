import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/edit_history.dart';
import '../../domain/entities/editor_start.dart';
import '../../domain/entities/editor_tool.dart';
import '../../domain/entities/exported_level.dart';

sealed class LevelEditorState extends Equatable {
  const LevelEditorState();

  @override
  List<Object?> get props => [];
}

final class EditorLoading extends LevelEditorState {
  const EditorLoading();
}

/// The start page could not load, or a level could not open.
final class EditorFailed extends LevelEditorState {
  const EditorFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Pick a level to edit or a scene to start a new one on.
final class EditorChoosing extends LevelEditorState {
  const EditorChoosing(this.start);

  final EditorStart start;

  @override
  List<Object?> get props => [start];
}

/// The result of Check, as far as it got.
sealed class ReviewStatus extends Equatable {
  const ReviewStatus();

  @override
  List<Object?> get props => [];
}

final class ReviewIdle extends ReviewStatus {
  const ReviewIdle();
}

final class ReviewRunning extends ReviewStatus {
  const ReviewRunning();
}

/// [stale]: the level changed after the check ran.
final class ReviewDone extends ReviewStatus {
  const ReviewDone(this.review, {this.stale = false});

  final LevelReview review;
  final bool stale;

  @override
  List<Object?> get props => [review, stale];
}

final class ReviewFailed extends ReviewStatus {
  const ReviewFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Editing a level.
final class EditorEditing extends LevelEditorState {
  const EditorEditing({
    required this.level,
    required this.scenes,
    this.history = const EditHistory(),
    this.tool = EditorTool.fittings,
    this.kind = FittingKinds.switch1,
    this.walkFlip,
    this.selection = const NoHit(),
    this.laneStart,
    this.dragging = const NoHit(),
    this.refusal,
    this.refusals = 0,
    this.review = const ReviewIdle(),
    this.exported,
    this.failure,
  });

  final Level level;

  /// Scene art the Level panel offers.
  final List<SceneRef> scenes;
  final EditHistory history;
  final EditorTool tool;

  /// The fitting kind a tap places.
  final FittingKind kind;

  /// The switch the next walk point flips, or null.
  final String? walkFlip;
  final LevelHit selection;

  /// The node a lane chain continues from.
  final String? laneStart;

  /// What a drag is moving, or [NoHit].
  final LevelHit dragging;

  /// Why the last edit was refused; [refusals] counts them so the same
  /// reason twice still shows twice.
  final EditRefusal? refusal;
  final int refusals;
  final ReviewStatus review;

  /// The last export, shown until closed.
  final ExportedLevel? exported;

  /// The last export failed.
  final Failure? failure;

  EditorEditing copyWith({
    Level? level,
    EditHistory? history,
    EditorTool? tool,
    FittingKind? kind,
    String? Function()? walkFlip,
    LevelHit? selection,
    String? Function()? laneStart,
    LevelHit? dragging,
    EditRefusal? Function()? refusal,
    int? refusals,
    ReviewStatus? review,
    ExportedLevel? Function()? exported,
    Failure? Function()? failure,
  }) => EditorEditing(
    level: level ?? this.level,
    scenes: scenes,
    history: history ?? this.history,
    tool: tool ?? this.tool,
    kind: kind ?? this.kind,
    walkFlip: walkFlip == null ? this.walkFlip : walkFlip(),
    selection: selection ?? this.selection,
    laneStart: laneStart == null ? this.laneStart : laneStart(),
    dragging: dragging ?? this.dragging,
    refusal: refusal == null ? this.refusal : refusal(),
    refusals: refusals ?? this.refusals,
    review: review ?? this.review,
    exported: exported == null ? this.exported : exported(),
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [
    level,
    scenes,
    history,
    tool,
    kind,
    walkFlip,
    selection,
    laneStart,
    dragging,
    refusal,
    refusals,
    review,
    exported,
    failure,
  ];
}
