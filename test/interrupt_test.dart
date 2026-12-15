import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/core/control_word.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu_mode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/keypad.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/text_lcd.dart';
import 'package:flutter_8_bit_cpu_simulator/core/microcode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/opcode.dart';
import 'package:flutter_test/flutter_test.dart';

const _extended = CpuMode.extended;

List<int> _assemble(String source) =>
    Assembler(mode: _extended, interrupts: true).assemble(source);

/// An Extended CPU with interrupts, running [source].
Cpu _cpu(String source) {
  final cpu = Cpu(mode: _extended)..setInterrupts(true);
  cpu.load(_assemble(source));
  return cpu;
}

/// The board's example: the main loop counts in `work`; every 40 cycles
/// the timer handler counts in `ticks` and shows it.
const _ticker = '''
start:  LDA delay
        STT
        EI
main:   LDA work
        ADI 1
        STA work
        JMP main
        .org 0x10
tick:   STA saveA
        LDA ticks
        ADI 1
        STA ticks
        OUT
        LDA delay
        STT
        LDA saveA
        RTI
delay:  .db 40
ticks:  .db 0
work:   .db 0
saveA:  .db 0
''';

void main() {
  group('assembler', () {
    test('EI, DI and RTI need the Interrupts switch', () {
      final off = Assembler(mode: _extended);
      for (final op in ['EI', 'DI', 'RTI']) {
        expect(() => off.assemble(op), throwsA(isA<AssemblerError>()));
      }
      expect(_assemble('EI\nDI\nRTI'), [0x33, 0x34, 0x35]);
    });

    test('.org pads with zeros, and a label on its line names the address', () {
      final result = Assembler(
        mode: _extended,
      ).assembleWithSourceMap('JMP 0\n.org 0x04\nhere: HLT\n');
      expect(result.machineCode, [0x06, 0x00, 0x00, 0x00, 0x0F]);
      expect(result.dataAddresses, containsAll([2, 3]));
      expect(result.symbols['HERE'], 4);
      final labelled = Assembler(
        mode: _extended,
      ).assembleWithSourceMap('NOP\nh: .org 3\nHLT');
      expect(labelled.symbols['H'], 3);
    });

    test('.org cannot go back over code', () {
      expect(
        () => Assembler(mode: _extended).assemble('NOP\nNOP\n.org 1\nHLT'),
        throwsA(isA<AssemblerError>()),
      );
    });
  });

  group('without the Interrupts switch', () {
    test('a stray EI byte runs as NOP and nothing interrupts', () {
      final cpu = Cpu(mode: _extended);
      // EI, then the timer: LDI 1, STT, then wait.
      cpu.load([0x33, 0x05, 0x01, 0x31, 0x00, 0x00, 0x0F]);
      cpu.run();
      expect(cpu.halted, isTrue);
      expect(cpu.interruptFlag, isFalse);
      expect(cpu.timerRequest, isTrue); // held, never served
      expect(cpu.stackPointer, Cpu.initialStackPointer);
    });
  });

  group('interrupt sequence', () {
    test('I is 0 after reset: nothing interrupts before EI', () {
      final cpu = _cpu('LDI 1\nSTT\nNOP\nNOP\nHLT');
      cpu.run();
      expect(cpu.timerRequest, isTrue);
      expect(cpu.stackPointer, Cpu.initialStackPointer);
    });

    test('INT saves PC then the flags, and jumps with I = 0', () {
      final cpu = _cpu('LDI 1\nSTT\nEI\nNOP\nHLT\n.org 0x10\nHLT');
      cpu.stepInstruction(); // LDI 1
      cpu.stepInstruction(); // STT
      cpu.stepInstruction(); // EI: the timer reaches 0 during it
      expect(cpu.timerRequest, isTrue);
      expect(cpu.pendingInterrupt, InterruptSource.timer);

      final returnTo = cpu.programCounter; // the NOP at 0x04
      final cyclesBefore = cpu.cycles;
      cpu.stepInstruction(); // the interrupt sequence, not the NOP
      expect(cpu.cycles - cyclesBefore, 5);
      expect(cpu.executedInterrupt, InterruptSource.timer);
      expect(cpu.programCounter, 0x10);
      expect(cpu.interruptFlag, isFalse);
      expect(cpu.ram[0xFF], returnTo);
      expect(cpu.ram[0xFE], 0x04); // I = 1, Z = 0, C = 0 when it struck
      expect(cpu.stackPointer, 0xFD);
      expect(cpu.instructions, 3); // INT is not an instruction
    });

    test('RTI restores the flags, I included, then PC', () {
      final cpu = _cpu(
        'LDI 1\nSTT\nEI\nNOP\nHLT\n'
        '.org 0x10\nLDI 0\nSTT\nRTI',
      );
      for (var i = 0; i < 4; i++) {
        cpu.stepInstruction(); // LDI, STT, EI, INT
      }
      cpu.stepInstruction(); // LDI 0
      cpu.stepInstruction(); // STT 0: request cleared
      final before = cpu.cycles;
      cpu.stepInstruction(); // RTI
      expect(cpu.cycles - before, 7);
      expect(cpu.programCounter, 0x04);
      expect(cpu.interruptFlag, isTrue);
      expect(cpu.stackPointer, Cpu.initialStackPointer);
      cpu.run();
      expect(cpu.halted, isTrue);
    });

    test('the saved flags keep a CMP result for the JZ after it (D1)', () {
      // The interrupt strikes between CMP (Z = 1) and JZ. The handler's
      // ADI clears Z, but RTI brings the program's flags back.
      final cpu = _cpu(
        '       JZ ok\n'
        '       HLT\n'
        'ok:    LDI 42\n'
        '       OUT\n'
        '       HLT\n'
        '       .org 0x10\n'
        '       ADI 1\n'
        '       LDI 0\n'
        '       STT\n'
        '       RTI',
      );
      cpu.zeroFlag = true;
      cpu.interruptFlag = true;
      cpu.timerRequest = true;
      cpu.run(maxTicks: 200);
      expect(cpu.halted, isTrue);
      expect(cpu.outputRegister, 42);
    });

    test('the ticker counts in the handler and in the main loop', () {
      final cpu = _cpu(_ticker);
      final program = Assembler(
        mode: _extended,
        interrupts: true,
      ).assembleWithSourceMap(_ticker);
      cpu.run(maxTicks: 1000);
      final ticks = cpu.ram[program.symbols['TICKS']!];
      final work = cpu.ram[program.symbols['WORK']!];
      expect(ticks, greaterThanOrEqualTo(10));
      expect(cpu.outputRegister, ticks);
      expect(work, greaterThan(ticks));
    });

    test('the timer goes before the keypad when both ask', () {
      final cpu = _cpu('LDI 1\nOUT 5\nEI\nNOP\nHLT');
      cpu.stepInstruction();
      cpu.stepInstruction();
      cpu.io.device<Keypad>()!.press('1');
      cpu.timerRequest = true;
      cpu.stepInstruction(); // EI
      expect(cpu.pendingInterrupt, InterruptSource.timer);
      cpu.timerRequest = false;
      expect(cpu.pendingInterrupt, InterruptSource.keypad);
    });

    test('step-back over an interrupt restores everything', () {
      final cpu = _cpu(_ticker);
      while (cpu.pendingInterrupt == null || cpu.microStep != 0) {
        cpu.tick();
      }
      final before = cpu.snapshot();
      final ram = List.of(cpu.ram);
      cpu.stepInstruction(); // INT
      expect(cpu.programCounter, 0x10);
      cpu.restore(before);
      expect(cpu.ram, ram);
      expect(cpu.interruptFlag, isTrue);
      expect(cpu.interrupt, isNull);
      expect(cpu.executedInterrupt, isNull);
      expect(cpu.stackPointer, Cpu.initialStackPointer);
      expect(cpu.pendingInterrupt, InterruptSource.timer);
    });
  });

  group('keypad interrupt', () {
    const echo =
        '       LDI 1\n'
        '       OUT 5      ; keypad interrupts on\n'
        '       EI\n'
        'wait:  JMP wait\n'
        '       .org 0x14\n'
        '       IN 5       ; reading the key clears the request\n'
        '       OUT\n'
        '       HLT';

    test('a key press runs the handler at 0x14', () {
      final cpu = _cpu(echo);
      cpu.run(maxTicks: 40);
      expect(cpu.halted, isFalse);
      cpu.io.device<Keypad>()!.press('7');
      cpu.run(maxTicks: 40);
      expect(cpu.halted, isTrue);
      expect(cpu.outputRegister, '7'.codeUnitAt(0));
      expect(cpu.io.interruptRequest, isFalse);
    });

    test('no request until OUT 5 turns the keypad interrupt on', () {
      final cpu = _cpu('EI\nwait: JMP wait');
      cpu.io.device<Keypad>()!.press('7');
      cpu.run(maxTicks: 40);
      expect(cpu.stackPointer, Cpu.initialStackPointer);
      expect(cpu.io.interruptRequest, isFalse);
    });

    test('reset and step-back cover the keypad enable', () {
      final cpu = _cpu(echo);
      cpu.stepInstruction(); // LDI 1
      final before = cpu.snapshot();
      cpu.stepInstruction(); // OUT 5
      final keypad = cpu.io.device<Keypad>()!;
      expect(keypad.interruptEnabled, isTrue);
      cpu.restore(before);
      expect(keypad.interruptEnabled, isFalse);
      cpu.stepInstruction();
      cpu.reset();
      expect(keypad.interruptEnabled, isFalse);
    });
  });

  group('control words past bit 31', () {
    test('every word is a sum of distinct signals', () {
      final words = [
        ...Microcode.interrupt,
        for (final op in Opcode.values)
          for (final c in [false, true])
            for (final z in [false, true])
              ...Microcode.executeSteps(op, mode: _extended, carry: c, zero: z),
      ];
      for (final word in words) {
        final sum = [
          for (final s in ControlWord.values)
            if (s.isActive(word)) s.hex,
        ].fold(0, (a, b) => a + b);
        expect(sum, word, reason: Microcode.describe(word));
      }
    });

    test('the signals above bit 31 read back', () {
      final last = Microcode.interrupt.last;
      expect(ControlWord.vo.isActive(last), isTrue);
      expect(ControlWord.id.isActive(last), isTrue);
      expect(ControlWord.j.isActive(last), isTrue);
      expect(ControlWord.ie.isActive(last), isFalse);
      expect(Microcode.describe(last), 'J|VO|ID');
    });
  });

  group('built-in programs', () {
    Cpu open(BuiltinProgramId id) {
      final program = BuiltinProgramList.all.firstWhere((p) => p.id == id);
      return Cpu(mode: program.mode)
        ..setInterrupts(program.interrupts)
        ..load(
          Assembler(
            mode: program.mode,
            interrupts: program.interrupts,
          ).assemble(program.code),
        );
    }

    test('the polling counter shows 1 to 5, 20 cycles or more apart', () {
      final cpu = open(BuiltinProgramId.timerPolling);
      final at = <int>[];
      final outputs = <int>[];
      cpu.onOutput = (v) {
        outputs.add(v);
        at.add(cpu.cycles);
      };
      cpu.run(maxTicks: 2000);
      expect(cpu.halted, isTrue);
      expect(outputs, [1, 2, 3, 4, 5]);
      for (var i = 1; i < at.length; i++) {
        expect(at[i] - at[i - 1], greaterThanOrEqualTo(20));
      }
    });

    test('the ticker counts ticks while the main loop runs', () {
      final cpu = open(BuiltinProgramId.timerTicker);
      final outputs = <int>[];
      cpu.onOutput = outputs.add;
      cpu.run(maxTicks: 1000);
      expect(outputs.take(5), [1, 2, 3, 4, 5]);
    });

    test('the keypad interrupt writes each key on the LCD', () {
      final cpu = open(BuiltinProgramId.keypadInterrupt);
      final keypad = cpu.io.device<Keypad>()!;
      cpu.run(maxTicks: 300);
      keypad.press('4');
      cpu.run(maxTicks: 100);
      keypad.press('2');
      cpu.run(maxTicks: 100);
      final lcd = cpu.io.device<TextLcd>()!;
      expect([lcd.charAt(0, 0), lcd.charAt(0, 1)], '42'.codeUnits);
      expect(cpu.halted, isFalse); // the main loop goes on
    });
  });
}
