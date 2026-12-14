// Writes the app icon and splash art as SVG, in app/brand/. Run from app/:
//
//   dart run tool/app_icon_art.dart
//   flutter test tool/app_icon_render.dart   # SVG -> launcher/splash PNGs
//
// The mark is logo S1 "Ω wire" from the design canvas (LogoFinal): a red
// phase wire bent into an ohm sign, landing on two brass screws. The tile is
// option B (Dec 14): dusk gradient with a warm lamp glow behind the mark.
//
// Everything is drawn on Android's 108 dp adaptive icon canvas. Launchers
// crop it to their own shape and only promise the centre 66 dp circle, so
// the mark is scaled to sit inside that circle. test/tool/app_icon_art_test
// fails if the committed SVGs fall out of date.
import 'dart:io';
import 'dart:math' as math;

void main() {
  for (final MapEntry(:key, :value) in appIconArt().entries) {
    File(key)
      ..createSync(recursive: true)
      ..writeAsStringSync(value);
    stdout.writeln('wrote $key');
  }
}

/// The two app builds. Dev gets a lamp-yellow work stripe so it is never
/// mixed up with the store build on a phone.
enum IconFlavor { prod, dev }

/// Folder of the source SVGs (and the store PNG), from app/.
const brandDir = 'brand';

String brandSvg(String name) => '$brandDir/$name.svg';

/// Every generated SVG, keyed by its path from app/.
Map<String, String> appIconArt() => {
  brandSvg('icon_foreground'): _canvas(_mark()),
  brandSvg('icon_monochrome'): _canvas(_monochrome()),
  brandSvg('splash_mark'): _canvas(_mark(), viewBox: _splashBox),
  for (final f in IconFlavor.values) ...{
    brandSvg(_name('icon_background', f)): _canvas(_background(f)),
    brandSvg(_name('icon_legacy', f)): _canvas(
      '<clipPath id="tile"><rect x="$_visibleMin" y="$_visibleMin" '
      'width="$_visibleSize" height="$_visibleSize" rx="16"/></clipPath>\n'
      '<g clip-path="url(#tile)">\n${_background(f)}${_mark()}</g>\n',
      viewBox: _visibleBox,
    ),
    brandSvg(_name('icon_full', f)): _canvas(_background(f) + _mark()),
  },
};

String _name(String base, IconFlavor f) =>
    f == IconFlavor.prod ? base : '${base}_${f.name}';

// ------------------------------------------------------------ geometry --

/// Adaptive icon canvas, in dp.
const _canvasSize = 108;

/// The 72 dp a launcher shows before its mask (18 dp bleed each side).
const _visibleMin = 18;
const _visibleSize = 72;
const _visibleBox = '$_visibleMin $_visibleMin $_visibleSize $_visibleSize';

/// The splash only needs the mark itself, with a little air round it.
const _splashBox = '20 20 68 68';

/// The mark is drawn in the canvas' own 100-unit space and centred on
/// (50, 51); 0.78 keeps its screws inside the 66 dp safe circle.
const _markScale = 0.78;
const _markTransform = 'translate(54 54) scale($_markScale) translate(-50 -51)';

/// The Ω: left lead, foot, the loop, foot, right lead.
const _omega = 'M30 74h10v-8a24 24 0 1 1 20 0v8h10';

/// The same Ω with shorter leads, so the knocked-out screw slots of the
/// one-colour icon are not filled in by the wire.
const _omegaShort = 'M36 74h4v-8a24 24 0 1 1 20 0v8h4';

const _screws = [(26.0, 74.0), (74.0, 74.0)];

// -------------------------------------------------------------- colours --

// Lantern Town tokens (OhmlyColors / BulbColors, design canvas LogoFinal).
const _dusk = '#1B2340';
const _duskTop = '#26315C';
const _duskBottom = '#141A33';
const _lamp = '#F2A93B';
const _phaseRed = '#C62F2A';
const _brassLight = '#FBE3A0';
const _brass = '#E9C46A';
const _brassDark = '#B8893A';
const _brassRing = '#7A5A1A';

// -------------------------------------------------------------- layers --

String _canvas(String body, {String viewBox = '0 0 108 108'}) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox" '
    'width="$_canvasSize" height="$_canvasSize">\n$body</svg>\n';

String _background(IconFlavor f) {
  final b = StringBuffer()
    ..write(
      '<linearGradient id="dusk" x1="0" y1="0" x2="0" y2="1">'
      '<stop offset="0" stop-color="$_duskTop"/>'
      '<stop offset="1" stop-color="$_duskBottom"/></linearGradient>\n',
    )
    ..write(
      '<radialGradient id="glow" cx="54" cy="56" r="46" '
      'gradientUnits="userSpaceOnUse">'
      '<stop offset="0" stop-color="$_lamp" stop-opacity="0.42"/>'
      '<stop offset="0.5" stop-color="$_lamp" stop-opacity="0.14"/>'
      '<stop offset="1" stop-color="$_lamp" stop-opacity="0"/>'
      '</radialGradient>\n',
    )
    ..write('<rect width="108" height="108" fill="$_dusk"/>\n')
    ..write('<rect width="108" height="108" fill="url(#dusk)"/>\n')
    ..write('<rect width="108" height="108" fill="url(#glow)"/>\n');
  if (f == IconFlavor.dev) b.write(_workStripe());
  return b.toString();
}

/// Dusk and lamp-yellow diagonal stripes along the bottom, below the screws.
String _workStripe() {
  const top = 82.0;
  const pitch = 8.0;
  final b = StringBuffer()
    ..write('<rect x="0" y="$top" width="108" height="26" fill="$_dusk"/>\n')
    ..write('<path fill="$_lamp" d="');
  for (var x = -26.0; x < _canvasSize; x += pitch) {
    // A band leaning right, as wide as half the pitch.
    b.write(
      'M${_n(x)} 108L${_n(x + 26)} ${_n(top)}'
      'H${_n(x + 26 + pitch / 2)}L${_n(x + pitch / 2)} 108Z',
    );
  }
  return (b..write('"/>\n')).toString();
}

String _mark() {
  final b = StringBuffer()
    ..write(
      '<radialGradient id="brass" cx="0.38" cy="0.35" r="0.7">'
      '<stop offset="0" stop-color="$_brassLight"/>'
      '<stop offset="0.55" stop-color="$_brass"/>'
      '<stop offset="1" stop-color="$_brassDark"/></radialGradient>\n',
    )
    ..write('<g transform="$_markTransform">\n')
    ..write(
      '<path d="$_omega" stroke="$_phaseRed" stroke-width="9" fill="none" '
      'stroke-linecap="round" stroke-linejoin="round"/>\n',
    );
  for (final (x, y) in _screws) {
    b
      ..write(
        '<circle cx="${_n(x)}" cy="${_n(y)}" r="8" fill="url(#brass)" '
        'stroke="$_brassRing" stroke-width="2"/>\n',
      )
      ..write(
        '<path d="M${_n(x - 4)} ${_n(y + 3)}l8 -6" stroke="$_brassRing" '
        'stroke-width="2.4"/>\n',
      );
  }
  return (b..write('</g>\n')).toString();
}

/// One colour, alpha only: Android 13+ tints it to the wallpaper. The screw
/// slots are cut out (even-odd) so the screws still read as screws.
String _monochrome() {
  final b = StringBuffer()
    ..write('<g transform="$_markTransform">\n')
    ..write(
      '<path d="$_omegaShort" stroke="#FFFFFF" stroke-width="9" fill="none" '
      'stroke-linecap="round" stroke-linejoin="round"/>\n',
    );
  for (final (x, y) in _screws) {
    b.write(
      '<path fill="#FFFFFF" fill-rule="evenodd" '
      'd="${_circle(x, y, 9)}${_slot(x, y)}"/>\n',
    );
  }
  return (b..write('</g>\n')).toString();
}

String _circle(double cx, double cy, double r) =>
    'M${_n(cx - r)} ${_n(cy)}a${_n(r)} ${_n(r)} 0 1 0 ${_n(2 * r)} 0'
    'a${_n(r)} ${_n(r)} 0 1 0 ${_n(-2 * r)} 0Z';

/// The screwdriver slot: a 2.6-wide bar from (cx-4.5, cy+3.5) to
/// (cx+4.5, cy-3.5), as a closed quad.
String _slot(double cx, double cy) {
  final (x1, y1, x2, y2) = (cx - 4.5, cy + 3.5, cx + 4.5, cy - 3.5);
  final len = math.sqrt(math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2));
  final (nx, ny) = (-(y2 - y1) / len * 1.3, (x2 - x1) / len * 1.3);
  return 'M${_n(x1 + nx)} ${_n(y1 + ny)}L${_n(x2 + nx)} ${_n(y2 + ny)}'
      'L${_n(x2 - nx)} ${_n(y2 - ny)}L${_n(x1 - nx)} ${_n(y1 - ny)}Z';
}

String _n(double v) {
  final s = v.toStringAsFixed(2);
  final t = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return t == '-0' ? '0' : t;
}
