import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk.dart';
import 'package:ohmly/features/room/presentation/widgets/walk/walk_timeline.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../helpers/fakes.dart';

void main() {
  const ms = Duration(milliseconds: 1);
  WalkTimeline timeline(List<Wire> placed) => WalkTimeline(
    report: const RunWalk(WalkRunner())(stairRoom(placed: placed))!,
    switchAt: const {'s1': LanePoint(0.8, 1.2), 's2': LanePoint(0.8, 3.6)},
    // 1 m/s and round timings, so the arithmetic is easy to follow.
    speed: 1,
    start: ms * 500,
    flip: ms * 400,
    watch: ms * 300,
    shrug: ms * 1000,
    end: ms * 200,
  );

  test('a passing walk: start, 4 walks with a reach and a watch, end', () {
    final t = timeline(stairsCrossed);
    // Walks of 0.7 m, 2.4 m, 2.4 m and 2.4 m.
    expect(t.total, ms * (500 + 7900 + 4 * (400 + 300) + 200));
    final first = t.at(Duration.zero);
    expect(first.pose, WalkerPose.stand);
    expect(first.feet, const LanePoint(0.3, 0.2));
    expect(first.shown, 0);
    expect(first.done, isFalse);
    expect(t.at(t.total).done, isTrue);
    expect(t.at(t.total).shown, 4);
  });

  test('walking moves the feet along the path and faces the way', () {
    final f = timeline(stairsCrossed).at(ms * (500 + 350));
    expect(f.pose, WalkerPose.walk);
    expect(f.feet.x, closeTo(0.65, 1e-9));
    expect(f.facing, 1);
    expect(f.stride, closeTo(0.35, 1e-9));
  });

  test('the switch flips half way through the reach, facing the switch', () {
    final t = timeline(stairsCrossed);
    final reachStart = ms * (500 + 700);
    final before = t.at(reachStart + ms * 100);
    expect(before.pose, WalkerPose.reach);
    expect(before.shown, 0);
    expect(before.facing, -1);
    expect(before.target, const LanePoint(0.8, 1.2));
    expect(t.at(reachStart + ms * 250).shown, 1);
  });

  test('a failing step: the walker shrugs there and the walk ends', () {
    final t = timeline(stairsOneTraveller);
    final f = t.at(t.total - ms);
    expect(f.pose, WalkerPose.shrug);
    expect(f.shown, 3);
    expect(f.feet, const LanePoint(1, 0.2));
    // Never walks on to the last stop.
    expect(t.total, ms * (500 + 5500 + 3 * (400 + 300) + 1000));
  });

  test('a short at the first flip stops the walk at the foot', () {
    final t = timeline(stairsShort);
    expect(t.at(t.total).shown, 1);
    expect(t.at(t.total - ms).pose, WalkerPose.shrug);
  });
}
