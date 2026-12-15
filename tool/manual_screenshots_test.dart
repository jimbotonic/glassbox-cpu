// Takes the user manual's screenshots, in every language, into
// assets/manual/<language>/. Not part of the test suite: run it after a
// change to the board or the devices, then check the pictures.
//
//   python3 tool/manual_fonts.py      # Roboto with arrows, once
//   flutter test tool/manual_screenshots_test.dart --update-goldens

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/dsky.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/keypad.dart';
import 'package:flutter_8_bit_cpu_simulator/cpu_board.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/editor_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/l10n.dart';
import 'package:flutter_8_bit_cpu_simulator/main.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/devices_panel.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/dsky_view.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/glass_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _load(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final bytes = File(path).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// The app's fonts. Roboto comes from tool/manual_fonts.py, with the
/// arrows widget tests cannot fall back to.
Future<void> _loadFonts() async {
  const merged = 'build/manual_fonts';
  if (!File('$merged/Roboto-Regular.ttf').existsSync()) {
    fail('Run python3 tool/manual_fonts.py first');
  }
  await _load('GoogleSansCode', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/GoogleSansCode-$w.ttf',
  ]);
  await _load('Roboto', [
    for (final w in ['Regular', 'Medium', 'Bold']) '$merged/Roboto-$w.ttf',
  ]);
}

/// The icon font, which widget tests otherwise draw as empty boxes.
Future<void> _loadIcons() async {
  final pubCache =
      Platform.environment['PUB_CACHE'] ??
      '${Platform.environment['HOME']}/.pub-cache';
  final package = Directory('$pubCache/hosted/pub.dev')
      .listSync()
      .whereType<Directory>()
      .lastWhere((d) => d.path.split('/').last.startsWith('fluentui_system_'));
  for (final style in ['Regular', 'Filled']) {
    final loader = FontLoader(
      'packages/fluentui_system_icons/FluentSystemIcons-$style',
    );
    final bytes = File(
      '${package.path}/lib/fonts/FluentSystemIcons-$style.ttf',
    ).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }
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

/// The app's CPU, driven directly: faster than the clock.
class _Driver {
  final WidgetTester t;
  final State board;
  _Driver(this.t) : board = t.state(find.byType(CPUBoard));

  Cpu get cpu => (board as dynamic).cpu as Cpu;

  void run(int cycles) {
    for (int i = 0; i < cycles && !cpu.halted; i++) {
      cpu.tick();
    }
  }

  void dsky(String key) {
    final d = cpu.io.device<Dsky>()!..press(key);
    for (int i = 0; i < 100000 && d.pending != null; i++) {
      cpu.tick();
    }
    run(300);
  }

  void keypad(String key) {
    final k = cpu.io.device<Keypad>()!..press(key);
    for (int i = 0; i < 100000 && k.pending != null; i++) {
      cpu.tick();
    }
  }

  /// Steers Snake to the dots, never straight back, until it has eaten
  /// [dots]: a snake with a body for the picture.
  void playSnake({required int dots}) {
    final symbols = ((board as dynamic).assembly as AssemblyResult).symbols;
    int ram(String name) => cpu.ram[symbols[name]!];
    // Key, step on the 16x16 board (8-bit wrap), as in Snake's dirs.
    const moves = [('2', 240), ('4', 255), ('6', 1), ('8', 16)];
    for (int beat = 0; beat < 400 && ram('SCORE') < dots; beat++) {
      final pos = ram('POS'), food = ram('FOOD'), step = ram('D');
      final dRow = (food >> 4) - (pos >> 4), dCol = (food & 15) - (pos & 15);
      final wanted = [
        if (dRow < 0) '2',
        if (dRow > 0) '8',
        if (dCol < 0) '4',
        if (dCol > 0) '6',
      ];
      final back = (256 - step) & 0xFF;
      for (final (key, move) in moves) {
        if (wanted.contains(key) && move != back && move != step) {
          keypad(key);
          break;
        }
      }
      run(130);
      if (cpu.halted) break;
    }
    run(400);
  }

  Future<void> show() async {
    // ignore: invalid_use_of_protected_member
    (board as dynamic).setState(() {});
    await t.pump(const Duration(milliseconds: 50));
  }
}

/// The devices column's card holding [widget].
Finder _card(Finder widget) =>
    find.ancestor(of: widget, matching: find.byType(GlassPanel)).first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await _loadFonts();
    await _loadIcons();
  });
  setUp(() => DevicesPanel.showAll.value = false);

  for (final lang in Lang.values) {
    final dir = '../assets/manual/${lang.code.toLowerCase()}';

    Future<void> start(WidgetTester t, double ratio) async {
      L10n.debugSet(lang);
      addTearDown(() => L10n.debugSet(Lang.en));
      t.view.physicalSize = Size(1911 * ratio, 925 * ratio);
      t.view.devicePixelRatio = ratio;
      addTearDown(t.view.reset);
      await t.pumpWidget(const CPUSimulatorApp());
      await t.pumpAndSettle();
    }

    testWidgets('${lang.code}: the board, playing Snake', (t) async {
      await start(t, 1);
      await _open(t, BuiltinProgramId.snake);
      final d = _Driver(t);
      d.playSnake(dots: 6);
      await d.show();
      await expectLater(
        find.byType(CPUSimulatorApp),
        matchesGoldenFile('$dir/board.png'),
      );
    });

    testWidgets('${lang.code}: Snake on the devices', (t) async {
      await start(t, 1);
      await _open(t, BuiltinProgramId.snake);
      final d = _Driver(t);
      d.playSnake(dots: 6);
      await d.show();
      await expectLater(
        find.byType(DevicesPanel),
        matchesGoldenFile('$dir/snake.png'),
      );
    });

    testWidgets('${lang.code}: the DSKY, V16 N36', (t) async {
      await start(t, 1);
      await _open(t, BuiltinProgramId.dsky);
      final d = _Driver(t);
      d.run(1000);
      for (final k in 'VERB 1 6 NOUN 3 6 ENTR'.split(' ')) {
        d.dsky(k);
      }
      d.run(30000);
      await d.show();
      await expectLater(
        _card(find.byType(DskyView)),
        matchesGoldenFile('$dir/dsky.png'),
      );
    });

    testWidgets('${lang.code}: the 1202 alarm', (t) async {
      await start(t, 1);
      await _open(t, BuiltinProgramId.alarm1202);
      final d = _Driver(t);
      d.run(3000);
      d.dsky('1');
      d.run(8000);
      await d.show();
      await expectLater(
        find.byType(DevicesPanel),
        matchesGoldenFile('$dir/alarm1202.png'),
      );
    });
  }
}
