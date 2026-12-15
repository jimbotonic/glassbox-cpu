// Shared by widget tests that pump the whole app: the real fonts, and a
// finder for the one layout of the top bar that is shown.
//
// Widget tests normally draw text in a placeholder font with wide square
// glyphs, which overflows panels that fit with the app's fonts.

import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _roboto =
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';

Future<void> loadAppFonts() async {
  final families = {
    'GoogleSansCode': [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'assets/fonts/GoogleSansCode-$w.ttf',
    ],
    'Roboto': [
      for (final w in ['Regular', 'Medium', 'Bold']) '$_roboto/Roboto-$w.ttf',
    ],
  };
  for (final MapEntry(key: family, value: paths) in families.entries) {
    final loader = FontLoader(family);
    for (final path in paths) {
      final bytes = File(path).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }
}

/// Whether the Roboto files [loadAppFonts] needs are in the Flutter SDK.
bool get appFontsFound => File('$_roboto/Roboto-Regular.ttf').existsSync();

/// The copy of [finder] that is laid out: the top bar builds one layout per
/// width and lays out only the first that fits.
Finder shown(Finder finder) {
  final element = finder.evaluate().firstWhere((e) {
    final box = e.renderObject;
    return box is RenderBox && box.attached && box.hasSize;
  });
  return find.byElementPredicate((e) => e == element);
}
