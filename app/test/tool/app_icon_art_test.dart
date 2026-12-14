import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/app_icon_art.dart';
import '../../tool/app_icon_render.dart';

/// The launcher icons and splash marks are generated from the brand SVGs.
/// If this fails, run in app/:
///
///   dart run tool/app_icon_art.dart
///   flutter test tool/app_icon_render.dart
///
/// and commit the new files.
void main() {
  test('the committed brand SVGs are up to date', () {
    for (final MapEntry(:key, :value) in appIconArt().entries) {
      final file = File(key);
      expect(file.existsSync(), isTrue, reason: '$key is missing');
      expect(file.readAsStringSync(), value, reason: '$key is out of date');
    }
  });

  test('every icon and splash PNG exists at its size', () {
    for (final job in appIconRasters()) {
      final file = File(job.out);
      expect(file.existsSync(), isTrue, reason: '${job.out} is missing');
      expect(_pngSize(file.readAsBytesSync()), (
        job.px,
        job.px,
      ), reason: '${job.out} should be ${job.px} px square');
    }
  });

  test('every PNG is drawn from a brand SVG', () {
    for (final job in appIconRasters()) {
      expect(appIconArt().keys, contains(job.svg), reason: job.out);
    }
  });

  test('each iOS flavor uses its own generated app icon set', () {
    for (final MapEntry(key: flavor, value: set) in iosAppIconSet.entries) {
      final xcconfig = File('ios/Flutter/Flavor-${flavor.name}.xcconfig')
          .readAsStringSync();
      expect(xcconfig, contains('ASSETCATALOG_COMPILER_APPICON_NAME = $set\n'));
      expect(
        appIconRasters().map((j) => j.out),
        contains(startsWith('ios/Runner/Assets.xcassets/$set.appiconset/')),
      );
    }
  });

  test('the adaptive icon points at the generated layers', () {
    final xml = File(
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
    ).readAsStringSync();
    for (final layer in ['background', 'foreground', 'monochrome']) {
      expect(xml, contains('@mipmap/ic_launcher_$layer'));
    }
  });
}

/// Width and height from a PNG's IHDR chunk.
(int, int) _pngSize(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  return (data.getUint32(16), data.getUint32(20));
}
