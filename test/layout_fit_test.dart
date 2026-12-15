// The board must fit: no panel overflows at any supported window size, in
// any language, and on a 1911 × 925 screen (a 1920 × 1080 display with the
// browser's bars) the Extended board shows whole, without scrolling.
//
// It loads the app's real fonts (app_fonts.dart): the placeholder font of
// widget tests has wider glyphs. New panels (the timer, interrupts) must
// keep it passing.

import 'package:flutter/material.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/app_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/l10n.dart';
import 'package:flutter_8_bit_cpu_simulator/main.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/datapath.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/row_grid.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_fonts.dart';

/// How far the column holding the datapath scrolls.
double _centreScroll(WidgetTester t) {
  final scrollable = find
      .ancestor(of: find.byType(Datapath), matching: find.byType(Scrollable))
      .first;
  return t.state<ScrollableState>(scrollable).position.maxScrollExtent;
}

/// The datapath's two columns line up row for row (D22): the cards of a
/// row share their top and bottom, but for one kept at its own height,
/// which shares the bottom.
void _expectRowsAligned(WidgetTester t, String reason) {
  final grid =
      find
              .descendant(
                of: find.byType(Datapath),
                matching: find.byType(RowGrid),
              )
              .evaluate()
              .single
              .renderObject!
          as RenderRowGrid;
  final tops = <int, double>{}, bottoms = <int, double>{};
  var child = grid.firstChild;
  while (child != null) {
    final d = child.parentData! as RowGridParentData;
    if (!d.between) {
      final last = d.row + d.span - 1;
      final top = d.offset.dy, bottom = top + child.size.height;
      if (d.stretch) {
        expect(tops.putIfAbsent(d.row, () => top), top, reason: reason);
      }
      expect(bottoms.putIfAbsent(last, () => bottom), bottom, reason: reason);
    }
    child = grid.childAfter(child);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fontsFound = appFontsFound;
  // Once for all tests: each load announces a font change, which schedules
  // a frame that would outlive the test that caused it.
  setUpAll(() async {
    if (fontsFound) await loadAppFonts();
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
            await t.tap(shown(find.textContaining(view, findRichText: true)));
            await t.pumpAndSettle();
            for (final mode in [a.classicLabel, a.extendedLabel]) {
              await t.tap(shown(find.textContaining(mode, findRichText: true)));
              await t.pumpAndSettle();
              expect(overflows, isEmpty, reason: '$view, $mode');
              _expectRowsAligned(t, '$view, $mode');
              if (whole) {
                expect(_centreScroll(t), 0, reason: '$view, $mode');
              }
            }
            // Extended with interrupts: T6-T7 and the I flag.
            await t.tap(shown(find.text(a.interruptsOn)));
            await t.pumpAndSettle();
            expect(overflows, isEmpty, reason: '$view, interrupts');
            _expectRowsAligned(t, '$view, interrupts');
            if (whole) {
              expect(_centreScroll(t), 0, reason: '$view, interrupts');
            }
            await t.tap(shown(find.text(a.interruptsOff)));
            await t.pumpAndSettle();
          }
        },
      );
    }
  }
}
