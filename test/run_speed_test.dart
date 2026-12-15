// Playing a game or a real-time program, as a student would: opening it
// sets the clock it is written for, the keypad says what its keys do and
// takes the computer's keys, and a fast run says it is too fast to follow.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/keypad.dart';
import 'package:flutter_8_bit_cpu_simulator/cpu_board.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/app_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/board_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/editor_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/main.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/devices_panel.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/top_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_fonts.dart';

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

Cpu _cpu(WidgetTester t) =>
    (t.state(find.byType(CPUBoard)) as dynamic).cpu as Cpu;

String _speed(WidgetTester t) =>
    TopBar.formatSpeed(t.widget<TopBar>(find.byType(TopBar)).speed);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fontsFound = appFontsFound;
  setUpAll(() async {
    if (fontsFound) await loadAppFonts();
  });
  setUp(() => DevicesPanel.showAll.value = false);

  testWidgets('Snake opens at 1 kHz, its arrows on the keys and the '
      "computer's arrow keys", skip: !fontsFound, (t) async {
    t.view.physicalSize = const Size(1911, 925);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const CPUSimulatorApp());
    await t.pumpAndSettle();
    expect(_speed(t), '2 Hz');

    await _open(t, BuiltinProgramId.snake);
    expect(_speed(t), '1 kHz');
    for (final key in ['2↑', '4←', '6→', '8↓']) {
      expect(find.text(key), findsOneWidget, reason: key);
    }
    expect(find.text(tBoard.dskyClickToType), findsOneWidget);

    // Click the keypad, then type: arrows press 2 4 6 8, in order.
    await t.tap(
      find.descendant(
        of: find.byType(DevicesPanel),
        matching: find.text('5'),
      ),
    );
    await t.pump();
    expect(find.text(tBoard.arrowKeys('2 4 6 8')), findsOneWidget);
    for (final arrow in [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await t.sendKeyEvent(arrow);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.keyA);
    await t.pump();
    final keypad = _cpu(t).io.device<Keypad>()!;
    expect(String.fromCharCodes(keypad.queued), '52468A');
    expect(find.text(tBoard.moreKeys(5)), findsOneWidget);
  });

  testWidgets('a fast run says so; paused, the strip narrates again', (
    t,
  ) async {
    t.view.physicalSize = const Size(1911, 925);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const CPUSimulatorApp());
    await t.pumpAndSettle();
    await _open(t, BuiltinProgramId.dsky);
    expect(_speed(t), '1 kHz');

    t.widget<TopBar>(find.byType(TopBar)).onRunToggle!();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text(tApp.fastRun('1 kHz')), findsOneWidget);
    expect(find.text(tApp.fastRunNext), findsOneWidget);
    final cycles = _cpu(t).cycles;
    expect(cycles, greaterThan(300), reason: 'the clock runs');

    t.widget<TopBar>(find.byType(TopBar)).onRunToggle!();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text(tApp.fastRun('1 kHz')), findsNothing);
    expect(find.text(tApp.fastRunNext), findsNothing);
  });

  test('the built-in games and real-time programs name their speed', () {
    final speeds = {
      for (final p in BuiltinProgramList.all)
        if (p.speed != null) p.id: p.speed,
    };
    for (final id in [
      BuiltinProgramId.snake,
      BuiltinProgramId.dsky,
      BuiltinProgramId.alarm1202,
      BuiltinProgramId.reactionTester,
      BuiltinProgramId.stopwatch,
    ]) {
      expect(speeds[id], 1000, reason: '$id counts its time in cycles');
    }
    for (final p in BuiltinProgramList.all) {
      if (p.speed != null) {
        expect(TopBar.speeds, contains(p.speed), reason: '${p.id}');
      }
      for (final key in p.keyHints.keys) {
        expect(Keypad.layout, contains(key), reason: '${p.id}');
      }
    }
  });
}
