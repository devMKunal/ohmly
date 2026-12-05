import 'dart:math' as math;

import 'package:ohmly_domain/ohmly_domain.dart';

/// What the walker is doing in a frame.
enum WalkerPose { stand, walk, reach, shrug }

/// One frame of the walk: where the walker is and what the room shows.
class WalkFrame {
  const WalkFrame({
    required this.feet,
    required this.facing,
    required this.stride,
    required this.pose,
    required this.poseProgress,
    required this.shown,
    this.target,
    this.done = false,
  });

  /// The point between the feet, in scene metres.
  final LanePoint feet;

  /// 1 facing right, -1 facing left.
  final int facing;

  /// Metres walked so far; drives the leg swing.
  final double stride;
  final WalkerPose pose;

  /// 0 to 1 through the current pose (the reach, the shrug).
  final double poseProgress;

  /// The walk step whose room is on screen.
  final int shown;

  /// The switch being reached for, in scene metres.
  final LanePoint? target;

  /// The walk is over: it reached the end or stopped at a failing step.
  final bool done;
}

/// Turns a played walk into timed segments: a pause at the door, walking
/// between path points, a reach at each stop (the switch flips half way
/// through), a pause to watch the lamp, and a shrug where a step fails.
/// The walker stops at the first failing step.
///
/// Pure Dart, so the timing is unit tested without a widget.
class WalkTimeline {
  WalkTimeline({
    required this.report,
    required Map<String, LanePoint> switchAt,
    required this.speed,
    required this.start,
    required this.flip,
    required this.watch,
    required this.shrug,
    required this.end,
  }) {
    final walk = report.walk;
    final stopAt = report.firstFailure;
    var t = Duration.zero;
    var walked = 0.0;
    var facing = 1;

    void add(_Segment s) {
      _segments.add(s);
      t += s.length;
    }

    var here = walk.path.first.at;
    add(_Segment.hold(t, start, here, facing, walked, 0, WalkerPose.stand));
    if (stopAt == 0) {
      add(_Segment.hold(t, shrug, here, facing, walked, 0, WalkerPose.shrug));
    } else {
      var step = 0;
      for (final p in walk.path.skip(1)) {
        final d = (p.at - here).length;
        if (d > 0) {
          if (p.at.x != here.x) facing = p.at.x > here.x ? 1 : -1;
          final secs = d / speed;
          add(
            _Segment.move(
              t,
              Duration(microseconds: (secs * 1e6).round()),
              here,
              p.at,
              facing,
              walked,
              step,
            ),
          );
          walked += d;
          here = p.at;
        }
        final id = p.flip;
        if (id == null) continue;
        step++;
        final target = switchAt[id];
        if (target != null && target.x != here.x) {
          facing = target.x > here.x ? 1 : -1;
        }
        add(
          _Segment.hold(
            t,
            flip,
            here,
            facing,
            walked,
            step - 1,
            WalkerPose.reach,
            target: target,
            flipsTo: step,
          ),
        );
        add(
          _Segment.hold(t, watch, here, facing, walked, step, WalkerPose.stand),
        );
        if (step == stopAt) {
          add(
            _Segment.hold(
              t,
              shrug,
              here,
              facing,
              walked,
              step,
              WalkerPose.shrug,
            ),
          );
          break;
        }
      }
      if (stopAt == null) {
        add(
          _Segment.hold(t, end, here, facing, walked, step, WalkerPose.stand),
        );
      }
    }
    total = t;
  }

  final WalkReport report;
  final double speed;
  final Duration start;
  final Duration flip;
  final Duration watch;
  final Duration shrug;
  final Duration end;
  final _segments = <_Segment>[];

  /// Length of the whole walk.
  late final Duration total;

  /// The frame at [t]; past the end it holds the last frame, marked done.
  WalkFrame at(Duration t) {
    if (t >= total) return _segments.last.frameAt(1, done: true);
    for (final s in _segments) {
      if (t < s.start + s.length) {
        final k = s.length == Duration.zero
            ? 1.0
            : (t - s.start).inMicroseconds / s.length.inMicroseconds;
        return s.frameAt(math.max(0, math.min(1, k)));
      }
    }
    return _segments.last.frameAt(1, done: true);
  }
}

class _Segment {
  _Segment.hold(
    this.start,
    this.length,
    this.from,
    this.facing,
    this.walked,
    this.shown,
    this.pose, {
    this.target,
    this.flipsTo,
  }) : to = from;

  _Segment.move(
    this.start,
    this.length,
    this.from,
    this.to,
    this.facing,
    this.walked,
    this.shown,
  ) : pose = WalkerPose.walk,
      target = null,
      flipsTo = null;

  final Duration start;
  final Duration length;
  final LanePoint from;
  final LanePoint to;
  final int facing;
  final double walked;
  final int shown;
  final WalkerPose pose;
  final LanePoint? target;

  /// The step shown from half way through a reach (the flip).
  final int? flipsTo;

  WalkFrame frameAt(double k, {bool done = false}) => WalkFrame(
    feet: from + (to - from) * k,
    facing: facing,
    stride: walked + (to - from).length * k,
    pose: pose,
    poseProgress: k,
    shown: flipsTo != null && k >= 0.5 ? flipsTo! : shown,
    target: target,
    done: done,
  );
}
