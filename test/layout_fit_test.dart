// The board must fit: no panel overflows at any supported window size, in
// any language, and on a 1911 × 925 screen (a 1920 × 1080 display with the
// browser's bars) the Extended board shows whole, without scrolling.
//
// Widget tests normally draw text in a placeholder font with wide square
// glyphs, so this test loads the app's real fonts: GoogleSansCode from the
// assets and Roboto from the Flutter SDK. New panels (the timer, interrupts)
// must keep it passing.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/app_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/l10n.dart';
import 'package:flutter_8_bit_cpu_simulator/main.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/datapath.dart';
import 'package:flutter_test/flutter_test.dart';

final _roboto =
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';

Future<void> _loadFonts() async {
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

/// The copy of [finder] that is laid out: the top bar builds one layout per
/// width and lays out only the first that fits.
Finder _shown(Finder finder) {
  final element = finder.evaluate().firstWhere((e) {
    final box = e.renderObject;
    return box is RenderBox && box.attached && box.hasSize;
  });
  return find.byElementPredicate((e) => e == element);
}

/// How far the column holding the datapath scrolls.
double _centreScroll(WidgetTester t) {
  final scrollable = find
      .ancestor(of: find.byType(Datapath), matching: find.byType(Scrollable))
      .first;
  return t.state<ScrollableState>(scrollable).position.maxScrollExtent;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fontsFound = File('$_roboto/Roboto-Regular.ttf').existsSync();
  // Once for all tests: each load announces a font change, which schedules
  // a frame that would outlive the test that caused it.
  setUpAll(() async {
    if (fontsFound) await _loadFonts();
  });

  const sizes = [
    Size(1340, 640), // the smallest window the app accepts
    Size(1440, 900),
    Size(1600, 900),
    Size(1911, 925), // must show the whole board
    Size(1920, 1080),
  ];

  for (final lang in Lang.values) {
    for (final size in sizes) {
      final whole = size.width >= 1911;
      testWidgets(
        '${lang.code} ${size.width.round()} × ${size.height.round()}: '
        '${whole ? 'fits without scrolling' : 'no overflow'}',
        skip: !fontsFound,
        (t) async {
          L10n.debugSet(lang);
          addTearDown(() => L10n.debugSet(Lang.en));
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);

          final overflows = <String>[];
          final report = FlutterError.onError!;
          FlutterError.onError = (details) {
            if (details.exceptionAsString().contains('overflowed')) {
              overflows.add(details.exceptionAsString().split('\n').first);
            } else {
              report(details);
            }
          };
          addTearDown(() => FlutterError.onError = report);

          await t.pumpWidget(const CPUSimulatorApp());
          await t.pumpAndSettle();
          final a = tApp;
          for (final view in [a.simple, a.detailed]) {
            await t.tap(_shown(find.textContaining(view, findRichText: true)));
            await t.pumpAndSettle();
            for (final mode in [a.classicLabel, a.extendedLabel]) {
              await t.tap(
                _shown(find.textContaining(mode, findRichText: true)),
              );
              await t.pumpAndSettle();
              expect(overflows, isEmpty, reason: '$view, $mode');
              if (whole) {
                expect(_centreScroll(t), 0, reason: '$view, $mode');
              }
            }
          }
        },
      );
    }
  }
}
