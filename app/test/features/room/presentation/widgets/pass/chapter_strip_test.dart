import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/domain/entities/chapter_progress.dart';
import 'package:ohmly/features/room/presentation/widgets/pass/chapter_strip.dart';
import 'package:ohmly/features/town/presentation/widgets/street_home_art.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  const all = Bulbs(solved: true, withinPar: true, noHints: true);
  const porch = Bulbs(solved: true, withinPar: false, noHints: false);

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChapterStrip(
            progress: ChapterProgress(
              chapter: 2,
              homes: [all, porch, Bulbs.none, null, null, null, null, null],
              current: 2,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('8 homes lit by their bulbs, the chapter and the count', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byType(StreetHomeArt), findsNWidgets(8));
    final art = tester
        .widgetList<StreetHomeArt>(find.byType(StreetHomeArt))
        .map((h) => h.lights)
        .toList();
    expect(art[0], (porch: true, ground: true, first: true));
    expect(art[1], (porch: true, ground: false, first: false));
    expect(art[2], noLights);
    expect(find.text(AppStrings.homesLitOf(2, 8)), findsOneWidget);
    expect(
      find.text(AppStrings.chapterStrip(AppStrings.areaNames[2]!, 2)),
      findsOneWidget,
    );
  });

  testWidgets('this level\'s home is bigger; unbuilt homes are faint', (
    tester,
  ) async {
    await pump(tester);
    final current = tester.getRect(
      find.descendant(
        of: find.byKey(const ValueKey('strip-home-2')),
        matching: find.byType(StreetHomeArt),
      ),
    );
    final other = tester.getRect(
      find.descendant(
        of: find.byKey(const ValueKey('strip-home-1')),
        matching: find.byType(StreetHomeArt),
      ),
    );
    expect(current.height, greaterThan(other.height));
    final faint = tester.widget<Opacity>(
      find.descendant(
        of: find.byKey(const ValueKey('strip-home-4')),
        matching: find.byType(Opacity),
      ),
    );
    expect(faint.opacity, TownLook.soonOpacity);
  });
}
