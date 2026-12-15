import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu_mode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/microcode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/opcode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/step_info.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

Cpu _load(String source) {
  final cpu = Cpu(mode: CpuMode.extended);
  cpu.load(Assembler(mode: CpuMode.extended).assemble(source));
  return cpu;
}

void main() {
  test('STT and LDT are one-byte, three-cycle instructions', () {
    final assembler = Assembler(mode: CpuMode.extended);
    expect(assembler.assemble('STT\nLDT'), [0x31, 0x32]);
    for (final op in [Opcode.stt, Opcode.ldt]) {
      expect(Microcode.stepCount(op, mode: CpuMode.extended), 3);
    }
  });

  test('STT is Extended only', () {
    expect(() => Assembler().assemble('STT'), throwsA(isA<AssemblerError>()));
  });

  test('the timer is idle after reset and raises no request', () {
    final cpu = _load('NOP\nNOP\nHLT');
    cpu.run();
    expect((cpu.timer, cpu.timerRequest), (0, false));
  });

  test('STT loads A, then the timer counts down one per cycle', () {
    final cpu = _load('LDI 3\nSTT\nNOP\nNOP\nHLT');
    cpu.stepInstruction(); // LDI 3
    cpu.stepInstruction(); // STT: loads 3 at its last step
    expect((cpu.timer, cpu.timerCounted), (3, false));

    cpu.tick();
    expect((cpu.timer, cpu.timerRequest), (2, false));
    cpu.tick();
    expect((cpu.timer, cpu.timerRequest), (1, false));
    cpu.tick();
    expect((cpu.timer, cpu.timerRequest), (0, true));
    expect(StepInfo.of(cpu).effects, contains(tApp.timerReachedZero));

    // Held at 0: no more counting, the request stays.
    cpu.stepInstruction();
    expect((cpu.timer, cpu.timerRequest, cpu.timerCounted), (0, true, false));
  });

  test('LDT reads the count before this cycle counts it', () {
    final cpu = _load('LDI 5\nSTT\nLDT\nHLT');
    cpu.stepInstruction(); // LDI 5
    cpu.stepInstruction(); // STT
    cpu.stepInstruction(); // LDT: counts 5 -> 4 -> 3, reads 3, then 2
    expect((cpu.registerA, cpu.timer), (3, 2));
    final info = StepInfo.of(cpu);
    expect(info.source, BusNode.timer);
    expect(info.destinations, [BusNode.registerA]);
  });

  test('STT clears a held request, and STT with 0 stops the timer', () {
    final cpu = _load('LDI 1\nSTT\nNOP\nLDI 0\nSTT\nHLT');
    cpu.stepInstruction(); // LDI 1
    cpu.stepInstruction(); // STT
    cpu.stepInstruction(); // NOP: 1 -> 0
    expect(cpu.timerRequest, isTrue);
    cpu.stepInstruction(); // LDI 0
    cpu.stepInstruction(); // STT 0
    expect((cpu.timer, cpu.timerRequest), (0, false));
    cpu.run();
    expect((cpu.timer, cpu.timerRequest), (0, false));
  });

  test('a timer polled with LDT: the loop ends when it reaches 0', () {
    final cpu = _load(
      'LDI 20\nSTT\n'
      'wait: LDT\nCMP zero\nJNZ wait\n' // LDT sets no flags: CMP does
      'LDI 1\nOUT\nHLT\n'
      'zero: .db 0',
    );
    cpu.run(maxTicks: 500);
    expect(cpu.halted, isTrue);
    expect(cpu.outputRegister, 1);
    expect(cpu.timer, 0);
  });

  test('reset and step-back restore the timer', () {
    final cpu = _load('LDI 4\nSTT\nNOP\nHLT');
    cpu.stepInstruction();
    cpu.stepInstruction();
    final saved = cpu.snapshot();
    cpu.stepInstruction();
    expect(cpu.timer, 1);
    cpu.restore(saved);
    expect((cpu.timer, cpu.timerCounted), (4, false));
    cpu.reset();
    expect((cpu.timer, cpu.timerRequest), (0, false));
  });
}
