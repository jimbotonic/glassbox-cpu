// The I/O devices fit their column: with the devices beside the datapath,
// a program's devices show whole, without scrolling, the LED matrix taking
// the height the others leave. Opened through the UI, as a student would.

import 'package:flutter/material.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/editor_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/l10n.dart';
import 'package:flutter_8_bit_cpu_simulator/main.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/devices_panel.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/dsky_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_fonts.dart';

/// How far the column holding the devices scrolls.
double _devicesScroll(WidgetTester t) {
  final scrollable = find
      .ancestor(of: find.byType(DevicesPanel), matching: find.byType(Scrollable))
      .first;
  return t.state<ScrollableState>(scrollable).position.maxScrollExtent;
}

/// Size of the LED matrix drawing, or null when the matrix is hidden.
Size? _matrixSize(WidgetTester t) {
  final paint = find.byWidgetPredicate(
    (w) =>
        w is CustomPaint &&
        w.painter.runtimeType.toString() == '_MatrixPainter',
  );
  if (paint.evaluate().isEmpty) return null;
  return t.getSize(paint);
}

Future<void> _open(WidgetTester t, BuiltinProgramId id) async {
  final e = tEditor;
  await t.tap(find.text(e.builtinPrograms));
  await t.pumpAndSettle();
  final name = find.text(e.programName(id));
  await t.scrollUntilVisible(
    name,
    200,
    scrollable: find
        .descendant(of: find.byType(Dialog), matching: find.byType(Scrollable))
        .first,
  );
  await t.tap(name);
  await t.pumpAndSettle();
  await t.tap(find.text(e.assembleAndLoad));
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fontsFound = appFontsFound;
  setUpAll(() async {
    if (fontsFound) await loadAppFonts();
  });
  setUp(() => DevicesPanel.showAll.value = false);

  // Programs with the most devices: matrix, keypad and buzzer; the full
  // DSKY and the buzzer; the compact DSKY, matrix and buzzer.
  const programs = {
    BuiltinProgramId.snake: 'matrix 16x16',
    BuiltinProgramId.dsky: 'full DSKY',
    BuiltinProgramId.alarm1202: 'compact DSKY, matrix 8x8',
  };
  // Whether the program shows the DSKY, and in its compact form.
  const dskyCompact = {
    BuiltinProgramId.dsky: false,
    BuiltinProgramId.alarm1202: true,
  };
  // Smallest side of the matrix drawing, by program and window height.
  final minGrid = {
    (BuiltinProgramId.snake, 925.0): 180.0,
    (BuiltinProgramId.snake, 1080.0): 300.0,
    (BuiltinProgramId.alarm1202, 925.0): 120.0,
    (BuiltinProgramId.alarm1202, 1080.0): 120.0,
  };

  for (final lang in Lang.values) {
    for (final size in const [Size(1911, 925), Size(1920, 1080)]) {
      testWidgets(
        '${lang.code} ${size.width.round()} × ${size.height.round()}: '
        'devices fit their column',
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
          for (final MapEntry(key: id, value: what) in programs.entries) {
            await _open(t, id);
            expect(overflows, isEmpty, reason: '$id');
            expect(_devicesScroll(t), 0, reason: '$id ($what) scrolls');
            final dsky = find.byType(DskyView);
            if (dskyCompact[id] case final compact?) {
              expect(dsky, findsOneWidget, reason: '$id shows the DSKY');
              expect(t.widget<DskyView>(dsky).compact, compact, reason: '$id');
            } else {
              expect(dsky, findsNothing, reason: '$id');
            }
            final grid = _matrixSize(t);
            if (minGrid[(id, size.height)] case final min?) {
              expect(grid, isNotNull, reason: '$id shows the matrix');
              expect(
                grid!.shortestSide,
                greaterThanOrEqualTo(min),
                reason: '$id: matrix ${grid.width} × ${grid.height}',
              );
            } else {
              expect(grid, isNull, reason: '$id does not use the matrix');
            }
          }
        },
      );
    }
  }
}
