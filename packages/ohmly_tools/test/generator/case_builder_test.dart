import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

LevelRecipe recipe(
  Map<String, LoadControl> control, {
  List<FittingPlan> extra = const [],
}) => LevelRecipe(
  id: 'r',
  title: 't',
  brief: 'b',
  scene: 'home_study',
  fittings: [
    FittingPlan(id: 'db', kind: FittingKinds.db, name: 'DB'),
    FittingPlan(id: 's1', kind: FittingKinds.switch1, name: 'S', spots: ['a']),
    FittingPlan(id: 'lamp1', kind: FittingKinds.lamp, name: 'L', spots: ['b']),
    FittingPlan(id: 'lamp2', kind: FittingKinds.lamp, name: 'M', spots: ['c']),
    ...extra,
  ],
  control: control,
);

void main() {
  const builder = CaseBuilder();

  test('one case per switch position, all off first', () {
    final cases = builder.build(
      recipe({'lamp1': const FollowsSwitch('s1'), 'lamp2': const AlwaysOn()}),
    );
    expect(
      [for (final c in cases) c.switches],
      [
        {'s1': 0},
        {'s1': 1},
      ],
    );
    expect(cases.first.expect, {
      'lamp1': ExpectedLoad.off,
      'lamp2': ExpectedLoad.bright,
    });
    expect(cases.last.expect, {
      'lamp1': ExpectedLoad.bright,
      'lamp2': ExpectedLoad.bright,
    });
  });

  test('a kept-off lamp is off in every case', () {
    final cases = builder.build(
      recipe({'lamp1': const FollowsSwitch('s1'), 'lamp2': const KeptOff()}),
    );
    expect(cases.map((c) => c.expect['lamp2']), everyElement(ExpectedLoad.off));
  });

  test('two switches give four cases; a spare switch changes nothing', () {
    final cases = builder.build(
      recipe(
        {
          'lamp1': const FollowsSwitch('s1'),
          'lamp2': const FollowsSwitch('s1'),
        },
        extra: [
          FittingPlan(
            id: 's2',
            kind: FittingKinds.switch1,
            name: 'Spare',
            spots: ['d'],
          ),
        ],
      ),
    );
    expect(cases, hasLength(4));
    for (final c in cases) {
      final want = c.switches['s1'] == 1
          ? ExpectedLoad.bright
          : ExpectedLoad.off;
      expect(c.expect.values, everyElement(want));
    }
  });

  test('only SP switches can be generated yet', () {
    expect(
      () => builder.build(
        recipe(
          {'lamp1': const FollowsSwitch('s1'), 'lamp2': const AlwaysOn()},
          extra: [
            FittingPlan(
              id: 's2',
              kind: FittingKinds.switch2,
              name: 'Two-way',
              spots: ['d'],
            ),
          ],
        ),
      ),
      throwsArgumentError,
    );
  });
}
