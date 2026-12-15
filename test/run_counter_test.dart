import 'package:flutter/material.dart';
import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/app_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/l10n.dart';
import 'package:flutter_8_bit_cpu_simulator/main.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/top_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_fonts.dart';

void main() {
  // Once for all tests: each load announces a font change.
  setUpAll(() async {
    if (appFontsFound) await loadAppFonts();
  });

  group('CPU counts', () {
    // Three instructions of three cycles each: fetch (2) + one step.
    final program = Assembler().assemble('LDI 3\nOUT\nHLT');

    test('cycles and completed instructions', () {
      final cpu = Cpu()..load(program);
      expect((cpu.cycles, cpu.instructions), (0, 0));
      cpu.tick();
      expect((cpu.cycles, cpu.instructions), (1, 0));
      cpu.tick();
      cpu.tick();
      expect((cpu.cycles, cpu.instructions), (3, 1));
      cpu.run();
      expect((cpu.cycles, cpu.instructions), (9, 3));
      cpu.tick(); // halted: the clock is stopped
      expect(cpu.cycles, 9);
    });

    test('reset clears them, step-back restores them', () {
      final cpu = Cpu()..load(program);
      cpu.stepInstruction();
      final saved = cpu.snapshot();
      cpu.stepInstruction();
      expect((cpu.cycles, cpu.instructions), (6, 2));
      cpu.restore(saved);
      expect((cpu.cycles, cpu.instructions), (3, 1));
      cpu.reset();
      expect((cpu.cycles, cpu.instructions), (0, 0));
    });
  });

  group('elapsed time', () {
    tearDown(() => L10n.debugSet(Lang.en));

    test('mm:ss.t under an hour, h:mm:ss from one hour on', () {
      expect(TopBar.formatElapsed(0), '00:00.0');
      expect(TopBar.formatElapsed(49.5), '00:49.5');
      expect(TopBar.formatElapsed(0.001), '00:00.0');
      expect(TopBar.formatElapsed(754.25), '12:34.2');
      expect(TopBar.formatElapsed(3725), '1:02:05');
    });

    test('uses the language decimal separator', () {
      L10n.debugSet(Lang.fr);
      expect(TopBar.formatElapsed(49.5), '00:49${tApp.decimalSeparator}5');
    });
  });

  testWidgets(
    'the top bar counts a step and undoes it on step-back',
    skip: !appFontsFound,
    (t) async {
      t.view.physicalSize = const Size(1920, 1080);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const CPUSimulatorApp());
      await t.pumpAndSettle();

      Finder counter(String text) => find.descendant(
        of: shown(find.byType(RunCounter)),
        matching: find.text(text),
      );

      expect(counter('0'), findsNWidgets(2));
      expect(counter('00:00.0'), findsWidgets);

      // One cycle at the default 2 Hz is half a second of clock time.
      await t.tap(shown(find.byTooltip(tApp.stepCycleTooltip)));
      await t.pump(const Duration(milliseconds: 150));
      expect(counter('1'), findsOneWidget); // cycles
      expect(counter('00:00.5'), findsOneWidget);

      await t.tap(shown(find.byTooltip(tApp.stepBackTooltip)));
      await t.pump();
      expect(counter('0'), findsNWidgets(2));
      expect(counter('00:00.5'), findsNothing);
    },
  );
}
