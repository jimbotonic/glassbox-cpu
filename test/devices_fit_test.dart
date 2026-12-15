// The I/O devices fit their column: with the devices beside the datapath,
// a program's devices show whole, without scrolling, the LED matrix taking
// the height the others leave. Opened through the UI, as a student would.

import 'package:flutter/material.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/editor_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/l10n.dart';
import 'package:flutter_8_bit_cpu_simulator/main.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/devices_panel.dart';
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

  // Programs with the most devices: matrix, keypad and buzzer; LCD,
  // keypad and buzzer; and all four.
  const programs = {
    BuiltinProgramId.snake: 'matrix 16x16',
    BuiltinProgramId.dsky: 'no matrix',
    BuiltinProgramId.alarm1202: 'matrix 8x8',
  };
  // Smallest side of the matrix drawing, by program and window height.
  final minGrid = {
    (BuiltinProgramId.snake, 925.0): 180.0,
    (BuiltinProgramId.snake, 1080.0): 300.0,
    (BuiltinProgramId.alarm1202, 925.0): 128.0,
    (BuiltinProgramId.alarm1202, 1080.0): 128.0,
  };
  // Display, LCD, keypad, buzzer and matrix are taller than the column
  // at 925 px: the 1202 alarm, the one program with all four devices,
  // scrolls there.
  final mayScroll = {(BuiltinProgramId.alarm1202, 925.0)};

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
            if (!mayScroll.contains((id, size.height))) {
              expect(_devicesScroll(t), 0, reason: '$id ($what) scrolls');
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
