import 'package:flutter/material.dart';
import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu_mode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/ports_used.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/board_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/devices_panel.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/hardware/hardware_controller.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> show(WidgetTester t, Cpu cpu, String? source) async {
  final used = source == null
      ? null
      : portsUsed(
          Assembler(mode: CpuMode.extended).assembleWithSourceMap(source),
          CpuMode.extended,
        );
  await t.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: DevicesPanel(
            cpu: cpu,
            onKey: (_) {},
            onDskyKey: (_) {},
            hardware: HardwareController(cpu),
            usedPorts: used,
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() => DevicesPanel.showAll.value = false);

  testWidgets('only the devices the program uses show', (t) async {
    t.view.physicalSize = const Size(1600, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final cpu = Cpu(mode: CpuMode.extended);
    final b = tBoard;

    // No program yet: everything.
    await show(t, cpu, null);
    expect(find.textContaining(b.textLcd.toUpperCase()), findsWidgets);
    expect(find.textContaining(b.ledMatrix.toUpperCase()), findsWidgets);
    expect(find.byTooltip(b.devicesShowAllTooltip), findsNothing);

    // The matrix only.
    await show(t, cpu, 'LDI 1\nOUT 3\nOUT 4\nHLT');
    expect(find.textContaining(b.ledMatrix.toUpperCase()), findsWidgets);
    expect(find.textContaining(b.textLcd.toUpperCase()), findsNothing);
    expect(find.textContaining(b.keypad.toUpperCase()), findsNothing);
    expect(find.text(b.dsky), findsNothing);

    // The DSKY, on its own ports.
    await show(t, cpu, 'LDI 0x80\nOUT 12\nHLT');
    expect(find.text(b.dsky), findsOneWidget);
    expect(find.textContaining(b.ledMatrix.toUpperCase()), findsNothing);
    await show(t, cpu, 'LDI 1\nOUT 3\nOUT 4\nHLT');

    // Show all, then back.
    await t.tap(find.byTooltip(b.devicesShowAllTooltip));
    await t.pump();
    expect(find.textContaining(b.textLcd.toUpperCase()), findsWidgets);
    await t.tap(find.byTooltip(b.devicesShowUsedTooltip));
    await t.pump();
    expect(find.textContaining(b.textLcd.toUpperCase()), findsNothing);

    // No device at all: one line instead of the cards.
    await show(t, cpu, 'LDI 1\nOUT\nHLT');
    expect(find.text(b.devicesNoneUsed), findsOneWidget);
    expect(find.textContaining(b.ledMatrix.toUpperCase()), findsNothing);
  });
}
