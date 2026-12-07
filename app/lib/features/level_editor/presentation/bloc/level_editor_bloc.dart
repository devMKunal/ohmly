import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/edit_history.dart';
import '../../domain/entities/editor_tool.dart';
import '../../domain/usecases/apply_level_edit.dart';
import '../../domain/usecases/export_level.dart';
import '../../domain/usecases/find_at.dart';
import '../../domain/usecases/load_editor_start.dart';
import '../../domain/usecases/open_level.dart';
import '../../domain/usecases/review_level.dart';
import '../../domain/usecases/start_new_level.dart';
import 'level_editor_event.dart';
import 'level_editor_state.dart';

/// The debug level editor: maps canvas gestures and panel actions to the
/// editing use cases, keeps Undo history, and runs Check and Export.
///
/// What a tap does depends on the tool: Fittings places the chosen kind
/// (or selects the fitting under the finger), Lanes adds nodes and chains
/// lanes between the nodes tapped, Walk appends walk points.
class LevelEditorBloc extends Bloc<LevelEditorEvent, LevelEditorState> {
  LevelEditorBloc({
    required this._loadStart,
    required this._openLevel,
    required this._startNew,
    required this._applyEdit,
    required this._findAt,
    required this._review,
    required this._export,
  }) : super(const EditorLoading()) {
    on<EditorStarted>(_onStarted);
    on<LevelOpened>(_onOpened);
    on<NewLevelRequested>(_onNew);
    on<ToolSelected>(
      (e, emit) => _edit(
        emit,
        (s) => s.copyWith(
          tool: e.tool,
          selection: const NoHit(),
          laneStart: () => null,
        ),
      ),
    );
    on<KindSelected>((e, emit) => _edit(emit, (s) => s.copyWith(kind: e.kind)));
    on<WalkFlipSelected>(
      (e, emit) => _edit(emit, (s) => s.copyWith(walkFlip: () => e.switchId)),
    );
    on<CanvasTapped>(_onTap);
    on<DragStarted>(_onDragStart);
    on<DragMoved>(_onDragMove);
    on<DragEnded>(_onDragEnd);
    on<EditRequested>(
      (e, emit) => _edit(emit, (s) => _withSelectionChecked(_apply(s, e.edit))),
    );
    on<SelectionCleared>(
      (e, emit) => _edit(
        emit,
        (s) => s.copyWith(selection: const NoHit(), laneStart: () => null),
      ),
    );
    on<UndoPressed>(_onUndo);
    on<CheckPressed>(_onCheck);
    on<SolverParAccepted>(_onSolverPar);
    on<ExportPressed>(_onExport);
    on<ExportClosed>(
      (e, emit) => _edit(
        emit,
        (s) => s.copyWith(exported: () => null, failure: () => null),
      ),
    );
  }

  final LoadEditorStart _loadStart;
  final OpenLevel _openLevel;
  final StartNewLevel _startNew;
  final ApplyLevelEdit _applyEdit;
  final FindAt _findAt;
  final ReviewLevel _review;
  final ExportLevel _export;

  /// Scene art for the Level panel, loaded with the start page.
  List<SceneRef> _scenes = const [];

  static const _history = EditHistory(depth: EditorLimits.historyDepth);

  Future<void> _onStarted(
    EditorStarted e,
    Emitter<LevelEditorState> emit,
  ) async {
    emit(const EditorLoading());
    (await _loadStart()).when(
      ok: (start) {
        _scenes = start.scenes;
        emit(EditorChoosing(start));
      },
      err: (f) => emit(EditorFailed(f)),
    );
  }

  Future<void> _onOpened(LevelOpened e, Emitter<LevelEditorState> emit) async {
    emit(const EditorLoading());
    (await _openLevel(e.levelId)).when(
      ok: (level) => emit(_editing(level)),
      err: (f) => emit(EditorFailed(f)),
    );
  }

  void _onNew(NewLevelRequested e, Emitter<LevelEditorState> emit) =>
      emit(_editing(_startNew(e.scene)));

  EditorEditing _editing(Level level) =>
      EditorEditing(level: level, scenes: _scenes, history: _history);

  /// Applies [change] when editing; ignores the event otherwise.
  void _edit(
    Emitter<LevelEditorState> emit,
    EditorEditing Function(EditorEditing) change,
  ) {
    if (state case final EditorEditing s) emit(change(s));
  }

  /// [edit] on [s]: the new level with the old one kept for Undo (unless
  /// [record] is false), or the refusal.
  EditorEditing _apply(EditorEditing s, LevelEdit edit, {bool record = true}) =>
      switch (_applyEdit(s.level, edit)) {
        Edited(:final level) => s.copyWith(
          level: level,
          history: record ? s.history.push(s.level) : null,
          review: _stale(s.review),
          refusal: () => null,
        ),
        Refused(:final reason) => s.copyWith(
          refusal: () => reason,
          refusals: s.refusals + 1,
        ),
      };

  static ReviewStatus _stale(ReviewStatus review) => switch (review) {
    ReviewDone(:final review) => ReviewDone(review, stale: true),
    ReviewRunning() || ReviewIdle() || ReviewFailed() => review,
  };

  void _onTap(CanvasTapped e, Emitter<LevelEditorState> emit) =>
      _edit(emit, (s) {
        final hit = _findAt(s.level, s.tool, e.at, e.reach);
        return switch (s.tool) {
          EditorTool.fittings => _tapFittings(s, hit, e.at),
          EditorTool.lanes => _tapLanes(s, hit, e.at),
          EditorTool.walk => _tapWalk(s, hit, e.at),
          EditorTool.cases || EditorTool.level || EditorTool.check => s,
        };
      });

  EditorEditing _tapFittings(EditorEditing s, LevelHit hit, LanePoint at) {
    if (hit is FittingHit) return s.copyWith(selection: hit);
    final next = _apply(s, AddFitting(s.kind, at));
    if (next.level == s.level) return next;
    return next.copyWith(selection: FittingHit(next.level.fittings.last.id));
  }

  EditorEditing _tapLanes(EditorEditing s, LevelHit hit, LanePoint at) {
    final from = s.laneStart;
    switch (hit) {
      case NodeHit(:final nodeId) when from == null:
        return s.copyWith(selection: hit, laneStart: () => nodeId);
      case NodeHit(:final nodeId) when from == nodeId:
        return s.copyWith(selection: const NoHit(), laneStart: () => null);
      case NodeHit(:final nodeId):
        final next = _apply(
          s,
          ConnectLanes(from!, nodeId, tracks: EditorLimits.laneTracks),
        );
        return next.copyWith(selection: hit, laneStart: () => nodeId);
      case LaneHit():
        return s.copyWith(selection: hit, laneStart: () => null);
      case FittingHit() || WalkPointHit() || NoHit():
        final added = _apply(s, AddLaneNode(at));
        final before = s.level.lanes?.nodes.keys.toSet() ?? const {};
        final node = added.level.lanes?.nodes.keys
            .where((id) => !before.contains(id))
            .firstOrNull;
        if (node == null) return added;
        if (from == null) {
          return added.copyWith(
            selection: NodeHit(node),
            laneStart: () => node,
          );
        }
        // One Undo step for the node and its lane.
        final joined = _apply(
          added,
          ConnectLanes(from, node, tracks: EditorLimits.laneTracks),
          record: false,
        );
        return joined.copyWith(selection: NodeHit(node), laneStart: () => node);
    }
  }

  EditorEditing _tapWalk(EditorEditing s, LevelHit hit, LanePoint at) {
    if (hit is WalkPointHit) return s.copyWith(selection: hit);
    final next = _apply(
      s,
      AddWalkPoint(
        at,
        flip: s.walkFlip,
        kind: s.level.walk?.kind ?? WalkKind.stairs,
      ),
    );
    if (next.level == s.level) return next;
    // A stop is placed once; the next point walks on.
    return next.copyWith(walkFlip: () => null, selection: const NoHit());
  }

  void _onDragStart(DragStarted e, Emitter<LevelEditorState> emit) =>
      _edit(emit, (s) {
        final hit = _findAt(s.level, s.tool, e.at, e.reach);
        final movable = switch (hit) {
          FittingHit() || NodeHit() || WalkPointHit() => true,
          LaneHit() || NoHit() => false,
        };
        if (!movable) return s;
        // Remember the level once for Undo; dropped again if nothing moves.
        return s.copyWith(
          dragging: hit,
          selection: hit,
          history: s.history.push(s.level),
        );
      });

  void _onDragMove(DragMoved e, Emitter<LevelEditorState> emit) =>
      _edit(emit, (s) {
        final edit = switch (s.dragging) {
          FittingHit(:final fittingId) => MoveFitting(fittingId, e.at),
          NodeHit(:final nodeId) => MoveLaneNode(nodeId, e.at),
          WalkPointHit(:final index) => MoveWalkPoint(index, e.at),
          LaneHit() || NoHit() => null,
        };
        if (edit == null) return s;
        return switch (_applyEdit(s.level, edit)) {
          Edited(:final level) => s.copyWith(
            level: level,
            review: _stale(s.review),
          ),
          Refused() => s,
        };
      });

  void _onDragEnd(DragEnded e, Emitter<LevelEditorState> emit) =>
      _edit(emit, (s) {
        if (s.dragging is NoHit) return s;
        final unmoved = s.history.levels.lastOrNull == s.level;
        return s.copyWith(
          dragging: const NoHit(),
          history: unmoved ? s.history.pop()!.$2 : null,
        );
      });

  void _onUndo(UndoPressed e, Emitter<LevelEditorState> emit) =>
      _edit(emit, (s) {
        final popped = s.history.pop();
        if (popped == null) return s;
        final (level, history) = popped;
        return s.copyWith(
          level: level,
          history: history,
          selection: const NoHit(),
          laneStart: () => null,
          dragging: const NoHit(),
          review: _stale(s.review),
        );
      });

  Future<void> _onCheck(CheckPressed e, Emitter<LevelEditorState> emit) async {
    if (state is! EditorEditing) return;
    final checked = (state as EditorEditing).level;
    _edit(
      emit,
      (s) => s.copyWith(tool: EditorTool.check, review: const ReviewRunning()),
    );
    final result = await _review(checked);
    _edit(
      emit,
      (s) => s.copyWith(
        review: result.when(
          ok: (review) => ReviewDone(review, stale: s.level != checked),
          err: ReviewFailed.new,
        ),
      ),
    );
  }

  void _onSolverPar(SolverParAccepted e, Emitter<LevelEditorState> emit) =>
      _edit(emit, (s) {
        final review = switch (s.review) {
          ReviewDone(:final review) => review,
          _ => null,
        };
        final par = review?.solverPar;
        if (review == null || par == null) return s;
        final l = s.level;
        // One Undo step: the par and the wiring hints place wires from.
        return _apply(
          _apply(
            s,
            SetLevelInfo(id: l.id, title: l.title, par: par, safety: l.safety),
          ),
          SetSolution(review.solution),
          record: false,
        );
      });

  Future<void> _onExport(
    ExportPressed e,
    Emitter<LevelEditorState> emit,
  ) async {
    if (state is! EditorEditing) return;
    final result = await _export((state as EditorEditing).level);
    _edit(
      emit,
      (s) => result.when(
        ok: (file) => s.copyWith(exported: () => file, failure: () => null),
        err: (f) => s.copyWith(exported: () => null, failure: () => f),
      ),
    );
  }

  /// Drops the selection or lane chain if the edit removed what it named.
  static EditorEditing _withSelectionChecked(EditorEditing s) {
    final lanes = s.level.lanes;
    final selected = switch (s.selection) {
      FittingHit(:final fittingId) => s.level.fittings.any(
        (f) => f.id == fittingId,
      ),
      NodeHit(:final nodeId) => lanes?.nodes.containsKey(nodeId) ?? false,
      LaneHit(:final a, :final b) =>
        lanes?.edges.any((e) => e.joins(a, b)) ?? false,
      WalkPointHit(:final index) => index < (s.level.walk?.path.length ?? 0),
      NoHit() => true,
    };
    final chain =
        s.laneStart == null || (lanes?.nodes.containsKey(s.laneStart) ?? false);
    return s.copyWith(
      selection: selected ? null : const NoHit(),
      laneStart: chain ? null : () => null,
    );
  }
}
