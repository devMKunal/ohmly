// Renders the brand SVGs (tool/app_icon_art.dart) into every launcher icon
// and splash PNG for Android and iOS, plus the Play Store icon. Run from
// app/ after changing the art:
//
//   dart run tool/app_icon_art.dart
//   flutter test tool/app_icon_render.dart
//
// It runs under `flutter test` so the SVGs are drawn by Flutter's own
// renderer (vector_graphics, as the app draws its art); no extra tools or
// packages are needed. The Android adaptive icon XMLs and splash themes
// that point at these files are plain resources in android/.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_graphics/vector_graphics.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

import 'app_icon_art.dart';

void main() {
  testWidgets('render app icons and splash marks', (tester) async {
    await tester.runAsync(() async {
      for (final job in appIconRasters()) {
        await _render(job);
        stdout.writeln('wrote ${job.out} (${job.px} px)');
      }
    });
  });
}

/// One PNG to draw: [svg] scaled to a [px] square, written to [out].
typedef RasterJob = ({String svg, String out, int px});

const _androidRes = 'android/app/src/main/res';
const _androidDevRes = 'android/app/src/dev/res';
const _iosAssets = 'ios/Runner/Assets.xcassets';

/// Android density buckets and their scale from dp.
const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

/// Legacy (API 24-25) launcher icon size, in dp.
const _legacyDp = 48;

/// Adaptive icon layer size, in dp.
const _adaptiveDp = 108;

/// Pre-Android 12 splash mark size, in dp; also the iOS launch image, in pt.
const splashMarkDp = 128;

/// Play Store listing icon, in px.
const _storePx = 512;

List<RasterJob> appIconRasters() => [
  for (final MapEntry(key: bucket, value: scale) in _densities.entries) ...[
    for (final (res, flavor) in [
      (_androidRes, IconFlavor.prod),
      (_androidDevRes, IconFlavor.dev),
    ]) ...[
      (
        svg: brandSvg(_flavored('icon_legacy', flavor)),
        out: '$res/mipmap-$bucket/ic_launcher.png',
        px: (_legacyDp * scale).round(),
      ),
      (
        svg: brandSvg(_flavored('icon_background', flavor)),
        out: '$res/mipmap-$bucket/ic_launcher_background.png',
        px: (_adaptiveDp * scale).round(),
      ),
    ],
    (
      svg: brandSvg('icon_foreground'),
      out: '$_androidRes/mipmap-$bucket/ic_launcher_foreground.png',
      px: (_adaptiveDp * scale).round(),
    ),
    (
      svg: brandSvg('icon_monochrome'),
      out: '$_androidRes/mipmap-$bucket/ic_launcher_monochrome.png',
      px: (_adaptiveDp * scale).round(),
    ),
    (
      svg: brandSvg('splash_mark'),
      out: '$_androidRes/drawable-$bucket/splash_mark.png',
      px: (splashMarkDp * scale).round(),
    ),
  ],
  for (final flavor in IconFlavor.values) ..._iosIcons(flavor),
  for (final (suffix, scale) in [('', 1), ('@2x', 2), ('@3x', 3)])
    (
      svg: brandSvg('splash_mark'),
      out: '$_iosAssets/LaunchImage.imageset/LaunchImage$suffix.png',
      px: splashMarkDp * scale,
    ),
  (
    svg: brandSvg('icon_full'),
    out: '$brandDir/play_store_icon.png',
    px: _storePx,
  ),
];

String _flavored(String base, IconFlavor f) =>
    f == IconFlavor.prod ? base : '${base}_${f.name}';

/// The iOS app icon set of each flavor, as named by
/// ASSETCATALOG_COMPILER_APPICON_NAME in ios/Flutter/Flavor-`flavor`.xcconfig.
const iosAppIconSet = {
  IconFlavor.prod: 'AppIcon',
  IconFlavor.dev: 'AppIcon-dev',
};

/// Every file the [flavor]'s iOS app icon set lists, at its listed size and
/// scale. iOS icons must be square and opaque; iOS rounds the corners
/// itself.
List<RasterJob> _iosIcons(IconFlavor flavor) {
  final dir = '$_iosAssets/${iosAppIconSet[flavor]}.appiconset';
  final contents = jsonDecode(
    File('$dir/Contents.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return [
    for (final image
        in (contents['images'] as List).cast<Map<String, dynamic>>())
      (
        svg: brandSvg(_flavored('icon_full', flavor)),
        out: '$dir/${image['filename']}',
        px:
            (double.parse((image['size'] as String).split('x').first) *
                    double.parse(
                      (image['scale'] as String).replaceAll('x', ''),
                    ))
                .round(),
      ),
  ];
}

Future<void> _render(RasterJob job) async {
  final bytes = encodeSvg(
    xml: File(job.svg).readAsStringSync(),
    debugName: job.svg,
    warningsAsErrors: true,
    // The optimizers need the native PathOps library, which is only set up
    // by the asset transformer; icons are drawn once, so skip them.
    enableMaskingOptimizer: false,
    enableClippingOptimizer: false,
    enableOverdrawOptimizer: false,
  );
  final info = await vg.loadPicture(_MemoryLoader(bytes), null);
  final recorder = ui.PictureRecorder();
  final scale = job.px / info.size.width;
  ui.Canvas(recorder)
    ..scale(scale)
    ..drawPicture(info.picture);
  final image = await recorder.endRecording().toImage(job.px, job.px);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(job.out)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
  image.dispose();
  info.picture.dispose();
}

class _MemoryLoader extends BytesLoader {
  const _MemoryLoader(this.bytes);

  final Uint8List bytes;

  @override
  Future<ByteData> loadBytes(_) async => ByteData.sublistView(bytes);
}
