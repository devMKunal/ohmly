// Writes the static town and street art as SVG, from the shared layout in
// lib/features/town/presentation/art/town_layout.dart. Run from app/:
//
//   dart run tool/town_art.dart
//
// The art is generated so the widgets that draw chips, glows and tap areas
// over it always agree with it; test/tool/town_art_test.dart fails if the
// committed files fall out of date. Colours follow the design canvas
// ("Town", "Street", "HouseLights").
import 'dart:io';

import 'package:ohmly/features/town/presentation/art/town_layout.dart';

void main() {
  for (final MapEntry(:key, :value) in townArt().entries) {
    File(key)
      ..createSync(recursive: true)
      ..writeAsStringSync(value);
    stdout.writeln('wrote $key');
  }
}

/// Every generated file, keyed by its path from app/.
Map<String, String> townArt() => {
  'assets/town/town_ground.svg': _ground(),
  for (final c in TownLayout.chapters) ...{
    'assets/town/area_${_two(c)}_dark.svg': _area(c, lit: false),
    'assets/town/area_${_two(c)}_lit.svg': _area(c, lit: true),
  },
  'assets/street/street_backdrop.svg': _streetBackdrop(),
  'assets/street/home_dark.svg': _home(_homeDark),
  'assets/street/home_porch.svg': _home(_homePorch),
  'assets/street/home_ground.svg': _home(_homeGround),
  'assets/street/home_first.svg': _home(_homeFirst),
  'assets/street/home_next.svg': _home(_homeNext),
};

String _two(int n) => n.toString().padLeft(2, '0');

String _n(double v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

String _svg(double w, double h, String body) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${_n(w)} ${_n(h)}" '
    'width="${_n(w)}" height="${_n(h)}">\n$body</svg>\n';

String _poly(List<ArtPoint> pts) =>
    'M${pts.map((p) => '${_n(p.x)} ${_n(p.y)}').join('L')}Z';

String _path(String d, String fill) => '<path d="$d" fill="$fill"/>\n';

// ---------------------------------------------------------------- town --

String _ground() {
  const t = TownLayout.islandTiles;
  final iso = TownLayout.iso;
  final b = StringBuffer()
    // No sky here: the town screen paints it behind the art, so it fills
    // any screen height. Crescent moon and a few stars.
    ..write('<circle cx="64" cy="112" r="18" fill="#F7E7C0"/>\n')
    ..write('<circle cx="72" cy="106" r="16" fill="#1A2147"/>\n')
    ..write('<g fill="#C9CDDB" opacity="0.6">');
  for (final (x, y, r) in const [
    (150.0, 70.0, 1.2),
    (240.0, 52.0, 1.0),
    (320.0, 90.0, 1.3),
    (360.0, 140.0, 1.0),
    (24.0, 160.0, 1.0),
    (110.0, 130.0, 1.0),
    (280.0, 150.0, 0.9),
  ]) {
    b.write('<circle cx="${_n(x)}" cy="${_n(y)}" r="${_n(r)}"/>');
  }
  b
    ..write('</g>\n')
    ..write(
      '<path d="M0 270Q90 230 180 254T390 240V${_n(TownLayout.height)}H0Z" '
      'fill="#1A2244" opacity="0.8"/>\n',
    );

  const depth = -TownLayout.islandDepth;
  // Island top, then its two cut edges.
  b
    ..write(
      _path(_poly([iso(0, 0), iso(t, 0), iso(t, t), iso(0, t)]), '#26315C'),
    )
    ..write(
      _path(
        _poly([iso(0, t), iso(t, t), iso(t, t, depth), iso(0, t, depth)]),
        '#10152B',
      ),
    )
    ..write(
      _path(
        _poly([iso(t, 0), iso(t, t), iso(t, t, depth), iso(t, 0, depth)]),
        '#161D3A',
      ),
    );

  // Roads between the plots, with dashed centre lines.
  for (final k in [1, 2]) {
    final r0 = TownLayout.plotStart(k) - TownLayout.roadTiles;
    final r1 = TownLayout.plotStart(k);
    b
      ..write(
        _path(
          _poly([iso(r0, 0), iso(r1, 0), iso(r1, t), iso(r0, t)]),
          '#3A4570',
        ),
      )
      ..write(
        _path(
          _poly([iso(0, r0), iso(t, r0), iso(t, r1), iso(0, r1)]),
          '#3A4570',
        ),
      );
  }
  for (final k in [1, 2]) {
    final r = TownLayout.plotStart(k) - TownLayout.roadTiles / 2;
    for (final (a, z) in [(iso(r, 0), iso(r, t)), (iso(0, r), iso(t, r))]) {
      b.write(
        '<path d="M${_n(a.x)} ${_n(a.y)}L${_n(z.x)} ${_n(z.y)}" '
        'stroke="#7D87B2" stroke-width="1" stroke-dasharray="4 5" '
        'opacity="0.8" fill="none"/>\n',
      );
    }
  }

  // A pad under each plot: village grass, market paving, city stone.
  for (final c in TownLayout.chapters) {
    final (i, j) = TownLayout.plotOrigin(c);
    const s = TownLayout.plotTiles;
    final pad = c <= 3 ? '#2B3A5E' : (c <= 6 ? '#2F3C68' : '#1C2445');
    b.write(
      _path(
        _poly([iso(i, j), iso(i + s, j), iso(i + s, j + s), iso(i, j + s)]),
        pad,
      ),
    );
  }
  return _svg(TownLayout.width, TownLayout.height, b.toString());
}

/// Lit and dark colours of the town (design canvas "Town").
typedef _Palette = ({
  String left,
  String right,
  String top,
  String roofFront,
  String roofBack,
  String gable,
  String window,
  String windowFront,
});

const _Palette _litPalette = (
  left: '#3E4B7C',
  right: '#2C3765',
  top: '#4A588E',
  roofFront: '#A8662A',
  roofBack: '#7A4A08',
  gable: '#6B4010',
  window: '#FFD36B',
  windowFront: '#FFE08F',
);

const _Palette _darkPalette = (
  left: '#2A3358',
  right: '#202848',
  top: '#30395F',
  roofFront: '#3A4570',
  roofBack: '#2E3A66',
  gable: '#283158',
  window: '#1A2140',
  windowFront: '#1A2140',
);

/// One chapter's plot: its buildings and trees, back to front. The lit
/// version is drawn over the dark one and faded in as bulbs are earned.
String _area(int chapter, {required bool lit}) {
  final c = lit ? _litPalette : _darkPalette;
  final (pi, pj) = TownLayout.plotOrigin(chapter);
  final iso = TownLayout.iso;
  final items = <(double, String)>[];

  var windowCount = 0;
  for (final bd in TownLayout.buildings(chapter)) {
    final i = pi + bd.u, j = pj + bd.v, w = bd.w, d = bd.d, h = bd.height;
    final s = StringBuffer()
      ..write(
        _path(
          _poly([
            iso(i + w, j),
            iso(i + w, j + d),
            iso(i + w, j + d, h),
            iso(i + w, j, h),
          ]),
          c.right,
        ),
      )
      ..write(
        _path(
          _poly([
            iso(i, j + d),
            iso(i + w, j + d),
            iso(i + w, j + d, h),
            iso(i, j + d, h),
          ]),
          c.left,
        ),
      );
    if (bd.roof == RoofKind.gable) {
      final rh = h + bd.roofHeight;
      s
        ..write(
          _path(
            _poly([
              iso(i, j, h),
              iso(i + w, j, h),
              iso(i + w, j + d / 2, rh),
              iso(i, j + d / 2, rh),
            ]),
            c.roofBack,
          ),
        )
        ..write(
          _path(
            _poly([
              iso(i + w, j, h),
              iso(i + w, j + d, h),
              iso(i + w, j + d / 2, rh),
            ]),
            c.gable,
          ),
        )
        ..write(
          _path(
            _poly([
              iso(i, j + d, h),
              iso(i + w, j + d, h),
              iso(i + w, j + d / 2, rh),
              iso(i, j + d / 2, rh),
            ]),
            c.roofFront,
          ),
        );
    } else {
      s.write(
        _path(
          _poly([
            iso(i, j, h),
            iso(i + w, j, h),
            iso(i + w, j + d, h),
            iso(i, j + d, h),
          ]),
          c.top,
        ),
      );
    }
    // Windows: one row per storey on both faces. In the lit plot most
    // windows glow; a fixed pattern leaves a few dark so it looks lived in.
    final floors = ((h - 4) / 12).floor().clamp(1, 99);
    for (var f = 0; f < floors; f++) {
      final z1 = 5.0 + f * 12, z2 = z1 + 6;
      for (var t = 0.25; t < d - 0.3; t += 0.6) {
        final on = windowCount++ % 5 != 3;
        s.write(
          _path(
            _poly([
              iso(i + w, j + t, z1),
              iso(i + w, j + t + 0.3, z1),
              iso(i + w, j + t + 0.3, z2),
              iso(i + w, j + t, z2),
            ]),
            on ? c.window : _darkPalette.window,
          ),
        );
      }
      for (var t = 0.25; t < w - 0.3; t += 0.6) {
        final on = windowCount++ % 5 != 3;
        s.write(
          _path(
            _poly([
              iso(i + t, j + d, z1),
              iso(i + t + 0.3, j + d, z1),
              iso(i + t + 0.3, j + d, z2),
              iso(i + t, j + d, z2),
            ]),
            on ? c.windowFront : _darkPalette.window,
          ),
        );
      }
    }
    items.add((bd.depthKey, s.toString()));
  }
  for (final (u, v) in TownLayout.trees(chapter)) {
    final foot = iso(pi + u, pj + v);
    final top = iso(pi + u, pj + v, 10);
    final trunkTop = iso(pi + u, pj + v, 6);
    items.add((
      u + v,
      '<path d="M${_n(foot.x)} ${_n(foot.y)}L${_n(trunkTop.x)} ${_n(trunkTop.y)}" '
          'stroke="#3A2E22" stroke-width="2"/>\n'
          '<circle cx="${_n(top.x)}" cy="${_n(top.y)}" r="7" fill="#21463F"/>\n'
          '<circle cx="${_n(top.x)}" cy="${_n(top.y - 3)}" r="3.5" fill="#2C5A4F"/>\n',
    ));
  }
  items.sort((a, b) => a.$1.compareTo(b.$1));
  return _svg(
    TownLayout.width,
    TownLayout.height,
    items.map((e) => e.$2).join(),
  );
}

// -------------------------------------------------------------- street --

String _streetBackdrop() => _svg(
  StreetLayout.width,
  StreetLayout.height,
  '<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">'
  '<stop offset="0" stop-color="#121834"/>'
  '<stop offset="0.55" stop-color="#1E2750"/>'
  '<stop offset="1" stop-color="#2B3566"/></linearGradient></defs>\n'
  '<rect width="390" height="844" fill="url(#sky)"/>\n'
  '<g fill="#C9CDDB" opacity="0.55"><circle cx="40" cy="150" r="1.2"/>'
  '<circle cx="300" cy="120" r="1"/><circle cx="350" cy="200" r="1.2"/>'
  '<circle cx="90" cy="230" r="1"/></g>\n'
  '<path d="M0 190Q100 160 200 180T390 170V844H0Z" fill="#1A2246"/>\n'
  '<path d="M0 420Q120 380 240 410T390 396V844H0Z" fill="#1E2850"/>\n',
);

String _home(String body) =>
    _svg(StreetLayout.homeArtWidth, StreetLayout.homeArtHeight, body);

// The two-storey home (design canvas "Street" and "HouseLights"), split
// into a dark home and one layer per light. Each layer covers exactly what
// that light changes, so they stack in any combination.

const _firstWindows = [20.0, 67.0, 114.0];
const _groundWindows = [20.0, 112.0];

String _darkWindow(double x, double y, double w, double h) =>
    '<rect x="${_n(x)}" y="${_n(y)}" width="${_n(w)}" height="${_n(h)}" rx="2" '
    'fill="#18203F" stroke="#11152A" stroke-width="1"/>'
    '<path d="M${_n(x + w / 2)} ${_n(y)}v${_n(h)}M${_n(x)} ${_n(y + h / 2)}h${_n(w)}" '
    'stroke="#2A3358" stroke-width="1"/>\n';

String _litWindow(double x, double y, double w, double h) =>
    '<rect x="${_n(x)}" y="${_n(y)}" width="${_n(w)}" height="${_n(h)}" rx="2" '
    'fill="#FFD36B" stroke="#11152A" stroke-width="1"/>'
    '<path d="M${_n(x + 2)} ${_n(y + 2)}v${_n(h - 4)}M${_n(x + w - 2)} ${_n(y + 2)}v${_n(h - 4)}" '
    'stroke="#E8963A" stroke-width="3"/>'
    '<path d="M${_n(x + w / 2)} ${_n(y)}v${_n(h)}" stroke="#11152A" stroke-width="1.2"/>\n';

String _rail(String colour) {
  final posts = [for (var x = 22; x <= 134; x += 16) 'M$x 88V100'].join();
  return '<g stroke="$colour" stroke-width="2" fill="none">'
      '<path d="M6 100V88H154V100"/><path d="$posts"/></g>\n';
}

final String _homeDark = [
  // Water tank on the roof.
  '<rect x="108" y="6" width="26" height="20" rx="3" fill="#11152A"/>\n',
  '<rect x="104" y="24" width="34" height="4" fill="#11152A"/>\n',
  // First floor.
  '<rect x="4" y="26" width="152" height="10" fill="#323C68"/>\n',
  '<rect x="8" y="36" width="144" height="66" fill="#2A3358"/>\n',
  for (final x in _firstWindows) _darkWindow(x, 48, 26, 34),
  // Balcony.
  '<rect x="2" y="100" width="156" height="7" fill="#323C68"/>\n',
  _rail('#4A5788'),
  // Ground floor.
  '<rect x="8" y="107" width="144" height="76" fill="#252D52"/>\n',
  for (final x in _groundWindows) _darkWindow(x, 122, 28, 36),
  '<rect x="64" y="128" width="32" height="55" rx="2" fill="#2A2440"/>\n',
  '<rect x="68" y="133" width="24" height="20" fill="#2F2A48"/>\n',
  '<circle cx="90" cy="158" r="1.8" fill="#E9C46A"/>\n',
  // Porch lamp, off.
  '<path d="M101 112h6v4" stroke="#11152A" stroke-width="2" fill="none"/>\n',
  '<path d="M103 116h10l-2 8h-6z" fill="#3A4570" stroke="#11152A" stroke-width="1"/>\n',
  // Steps.
  '<rect x="58" y="183" width="44" height="4" fill="#5C6273"/>\n',
  '<rect x="54" y="187" width="52" height="4" fill="#4B5563"/>\n',
].join();

/// Light 1 (solved): the porch lamp, its light cone and the lit door.
final String _homePorch = [
  '<defs><linearGradient id="cone" x1="0" y1="0" x2="0" y2="1">'
      '<stop offset="0" stop-color="#FFE7A3" stop-opacity="0.7"/>'
      '<stop offset="1" stop-color="#FFE7A3" stop-opacity="0"/>'
      '</linearGradient></defs>\n',
  '<rect x="64" y="128" width="32" height="55" rx="2" fill="#7A5634"/>\n',
  '<rect x="68" y="133" width="24" height="20" fill="#8A6440"/>\n',
  '<circle cx="90" cy="158" r="1.8" fill="#E9C46A"/>\n',
  '<path d="M100 122L84 183H136L116 122Z" fill="url(#cone)"/>\n',
  '<path d="M101 112h6v4" stroke="#11152A" stroke-width="2" fill="none"/>\n',
  '<path d="M103 116h10l-2 8h-6z" fill="#FFE7A3" stroke="#11152A" stroke-width="1"/>\n',
].join();

/// Light 2 (within par): the ground floor and the balcony slab over it.
final String _homeGround = [
  '<rect x="2" y="100" width="156" height="7" fill="#5A6698"/>\n',
  // The wall either side of the door, so a lit door from the porch layer
  // underneath stays visible.
  '<path d="M8 107H152V183H96V128H64V183H8Z" fill="#3E4B80"/>\n',
  for (final x in _groundWindows) _litWindow(x, 122, 28, 36),
].join();

/// Light 3 (no hints): the first floor and its balcony rail.
final String _homeFirst = [
  '<rect x="4" y="26" width="152" height="10" fill="#56649A"/>\n',
  '<rect x="8" y="36" width="144" height="66" fill="#46548A"/>\n',
  for (final x in _firstWindows) _litWindow(x, 48, 26, 34),
  _rail('#9AA1B2'),
].join();

/// The next level's home: dashed amber outlines where its lights will go.
final String _homeNext = [
  for (final x in _firstWindows)
    '<rect x="${_n(x)}" y="48" width="26" height="34" rx="2" fill="none" '
        'stroke="#F2A93B" stroke-width="1.6" stroke-dasharray="3 2"/>\n',
  for (final x in _groundWindows)
    '<rect x="${_n(x)}" y="122" width="28" height="36" rx="2" fill="none" '
        'stroke="#F2A93B" stroke-width="1.6" stroke-dasharray="3 2"/>\n',
  '<rect x="64" y="128" width="32" height="55" rx="2" fill="none" '
      'stroke="#F2A93B" stroke-width="1.6" stroke-dasharray="3 2"/>\n',
].join();
