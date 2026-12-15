import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu_mode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/disassembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/dsky.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/io_ports.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/keypad.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/led_matrix.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/text_lcd.dart';
import 'package:flutter_8_bit_cpu_simulator/core/microcode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/step_info.dart';
import 'package:flutter_test/flutter_test.dart';

const extended = CpuMode.extended;

Cpu cpuWith(String source) =>
    Cpu(mode: extended)..load(Assembler(mode: extended).assemble(source));

TextLcd lcdOf(Cpu cpu) => cpu.io.device<TextLcd>()!;
LedMatrix matrixOf(Cpu cpu) => cpu.io.device<LedMatrix>()!;
Keypad keypadOf(Cpu cpu) => cpu.io.device<Keypad>()!;

String lcdLine(TextLcd lcd, int row) => String.fromCharCodes([
  for (int c = 0; c < TextLcd.columns; c++) lcd.charAt(row, c),
]);

void main() {
  group('assembler', () {
    final asm = Assembler(mode: extended);

    test('OUT picks its form by the operand', () {
      expect(asm.assemble('OUT'), [0x0E]);
      expect(asm.assemble('OUT 2'), [0x18, 0x02]);
      expect(asm.assemble('IN 5'), [0x19, 0x05]);
      expect(asm.assemble('.equ LCD 2\nOUT LCD'), [0x18, 0x02]);
    });

    test('ports are 0-255 and IN needs one', () {
      expect(
        () => asm.assemble('OUT 256'),
        throwsA(
          isA<AssemblerError>().having(
            (e) => e.message,
            'message',
            contains('Port must be 0-255'),
          ),
        ),
      );
      expect(() => asm.assemble('IN'), throwsA(isA<AssemblerError>()));
    });

    test('Classic keeps plain OUT and rejects ports', () {
      final classic = Assembler();
      expect(classic.assemble('OUT'), [0xE0]);
      expect(
        () => classic.assemble('OUT 1'),
        throwsA(
          isA<AssemblerError>().having(
            (e) => e.message,
            'message',
            contains('Extended'),
          ),
        ),
      );
    });

    test('disassembles port instructions', () {
      expect(
        Disassembler.disassemble(0x18, mode: extended, operand: 3),
        'OUT 3',
      );
      expect(Disassembler.sweep([0x19, 5, 0x0F], mode: extended), [
        'IN 5',
        '  └ operand',
        'HLT',
      ]);
    });
  });

  group('cpu', () {
    test('OUT port runs PI then DI', () {
      final cpu = cpuWith('LDI 0x41\nOUT 2\nHLT');
      cpu.stepInstruction(); // LDI
      final words = <String>[];
      do {
        cpu.tick();
        words.add(Microcode.describe(cpu.controlWord));
      } while (cpu.microStep != 0);
      expect(words, ['MI|CO', 'RO|II|CE', 'MI|CO', 'RO|CE|PI', 'AO|DI']);
      expect(cpu.portRegister, 2);
      expect(lcdOf(cpu).charAt(0, 0), 0x41);
    });

    test('OUT 0 and plain OUT both feed the display', () {
      final outputs = <int>[];
      final cpu = cpuWith('LDI 7\nOUT\nLDI 9\nOUT 0\nHLT')
        ..onOutput = outputs.add;
      cpu.run();
      expect(outputs, [7, 9]);
      expect(cpu.outputRegister, 9);
    });

    test('IN reads a device into A without touching the flags', () {
      final cpu = cpuWith('IN 5\nHLT');
      keypadOf(cpu).press('7');
      cpu.zeroFlag = true;
      cpu.run();
      expect(cpu.registerA, '7'.codeUnitAt(0));
      expect(cpu.zeroFlag, isTrue);
      expect(keypadOf(cpu).pending, isNull, reason: 'read once');
    });

    test('an unconnected port reads 0', () {
      final cpu = cpuWith('LDI 1\nIN 200\nHLT')..run();
      expect(cpu.registerA, 0);
    });

    test('listeners see every port write, port 0 included', () {
      final writes = <(int, int)>[];
      final cpu = cpuWith('LDI 3\nOUT\nOUT 4\nHLT');
      cpu.io.addListener((p, v) => writes.add((p, v)));
      cpu.run();
      expect(writes, [(0, 3), (4, 3)]);
    });

    test('step-back restores device state', () {
      final cpu = cpuWith('LDI 0x38\nOUT 3\nLDI 0xFF\nOUT 4\nHLT');
      cpu.stepInstruction();
      cpu.stepInstruction();
      cpu.stepInstruction();
      final before = cpu.snapshot();
      cpu.stepInstruction(); // lights a row
      expect(matrixOf(cpu).rows, isNot(everyElement(0)));
      cpu.restore(before);
      expect(matrixOf(cpu).rows, everyElement(0));
      expect(cpu.portRegister, 3);
    });

    test('reset powers the devices off', () {
      final cpu = cpuWith('LDI 0x0C\nOUT 1\nHLT')..run();
      expect(lcdOf(cpu).displayOn, isTrue);
      cpu.reset();
      expect(lcdOf(cpu).displayOn, isFalse);
    });

    test('step info names the port', () {
      final cpu = cpuWith('LDI 0x41\nOUT 2\nIN 5\nHLT');
      cpu.stepInstruction();
      for (int i = 0; i < 5; i++) {
        cpu.tick();
      }
      var info = StepInfo.of(cpu);
      expect(info.purpose, 'OUT 2');
      expect(info.destinationLabels, ['port 2 (LCD data)']);
      expect(info.source, BusNode.registerA);
      for (int i = 0; i < 5; i++) {
        cpu.tick();
      }
      info = StepInfo.of(cpu);
      expect(info.source, BusNode.device);
      expect(info.sourceLabel, 'port 5 (keypad)');
    });
  });

  group('text LCD', () {
    late TextLcd lcd;
    setUp(() => lcd = TextLcd(commandPort: 1, dataPort: 2));
    void cmd(int v) => lcd.write(1, v);
    void text(String s) {
      for (final c in s.codeUnits) {
        lcd.write(2, c);
      }
    }

    test('is off after power-on', () {
      expect(lcd.displayOn, isFalse);
      cmd(0x0E);
      expect(lcd.displayOn, isTrue);
      expect(lcd.cursorOn, isTrue);
      expect(lcd.blinkOn, isFalse);
    });

    test('writes move the cursor; 0xC0 starts line 2', () {
      text('HI');
      cmd(0xC0);
      text('YO');
      expect(lcdLine(lcd, 0).trimRight(), 'HI');
      expect(lcdLine(lcd, 1).trimRight(), 'YO');
      expect(lcd.read(1), 0x42, reason: 'address counter');
    });

    test('line 1 continues at line 2 after 40 characters', () {
      text('x' * 40);
      expect(lcd.address, 0x40);
      text('!');
      expect(lcd.charAt(1, 0), 0x21);
    });

    test('clear and home', () {
      text('ABC');
      cmd(0x18); // shift display left
      expect(lcd.displayShift, 1);
      expect(lcd.charAt(0, 0), 0x42);
      cmd(0x02);
      expect(lcd.displayShift, 0);
      expect(lcd.address, 0);
      cmd(0x01);
      expect(lcdLine(lcd, 0), ' ' * 16);
    });

    test('entry mode can move left and shift the display', () {
      cmd(0x85);
      cmd(0x04); // move left
      text('AB');
      expect(lcd.charAt(0, 5), 0x41);
      expect(lcd.charAt(0, 4), 0x42);
      cmd(0x07); // move right, shift display on each write
      text('C');
      expect(lcd.displayShift, 1);
    });

    test('cursor column follows the address and the shift', () {
      cmd(0x83);
      expect(lcd.cursorColumn(0), 3);
      expect(lcd.cursorColumn(1), isNull);
      cmd(0x18);
      expect(lcd.cursorColumn(0), 2);
    });

    test('CGRAM defines custom characters', () {
      cmd(0x48); // character 1, row 0
      for (final row in [0x1F, 0x11, 0x11, 0x11, 0x11, 0x11, 0x1F, 0x00]) {
        lcd.write(2, row);
      }
      expect(lcd.customGlyph(1).first, 0x1F);
      expect(lcd.customGlyph(9), lcd.customGlyph(1), reason: 'mirrored');
      cmd(0x80);
      lcd.write(2, 1);
      expect(lcd.charAt(0, 0), 1);
    });

    test('reading data returns the character and moves on', () {
      text('Q');
      cmd(0x80);
      expect(lcd.peek(2), 0x51);
      expect(lcd.read(2), 0x51);
      expect(lcd.address, 1);
    });
  });

  group('LED matrix and keypad', () {
    test('data bytes fill rows in turn', () {
      final m = LedMatrix(rowPort: 3, dataPort: 4);
      m.write(3, 6);
      m.write(4, 0x81);
      m.write(4, 0xFF);
      expect(m.rows[6], 0x81);
      expect(m.rows[7], 0xFF);
      expect(m.selectedRow, 0);
      expect(m.isLit(6, 0), isTrue);
      expect(m.isLit(6, 1), isFalse);
    });

    test('the 16x16 interface is 32 bytes of video memory', () {
      final m = LedMatrix(
        rowPort: 3,
        dataPort: 4,
        addressPort: 7,
        pixelPort: 8,
      );
      expect(m.usedVideo, isFalse);
      // Cell row*16+col is in byte cell/8: row 5, column 9 -> byte 11.
      m.write(7, (5 * 16 + 9) >> 3);
      m.write(8, 0x40); // bit 6: column 8 + 1
      expect(m.usedVideo, isTrue);
      expect(m.isLedLit(5, 9), isTrue);
      expect(m.isLedLit(5, 8), isFalse);
      expect(m.selectedByte, 12, reason: 'moves to the next byte');
      expect(m.read(7), 12);
      m.write(7, 11);
      expect(m.read(8), 0x40, reason: 'read back, without moving on');
      expect(m.selectedByte, 11);
      // The last byte wraps to the first.
      m.write(7, 31);
      m.write(8, 1);
      expect(m.isLedLit(15, 15), isTrue);
      expect(m.selectedByte, 0);
    });

    test('an 8x8 pixel lights 2x2 LEDs', () {
      final m = LedMatrix(
        rowPort: 3,
        dataPort: 4,
        addressPort: 7,
        pixelPort: 8,
      );
      m.write(3, 2);
      m.write(4, 0x10); // row 2, column 3
      for (final (r, c) in [(4, 6), (4, 7), (5, 6), (5, 7)]) {
        expect(m.isLedLit(r, c), isTrue, reason: '($r, $c)');
      }
      expect(m.isLedLit(4, 8), isFalse);
      expect(m.isLedLit(6, 6), isFalse);
      expect(m.usedVideo, isFalse);
    });

    test('step-back, reset and replay cover the 16x16 interface', () {
      LedMatrix fresh() => LedMatrix(
        rowPort: 3,
        dataPort: 4,
        addressPort: 7,
        pixelPort: 8,
      );
      final m = fresh();
      // Nothing of it to replay until the program uses it.
      expect(m.replay().any((w) => w.$1 == 7 || w.$1 == 8), isFalse);
      m.write(7, 30);
      m.write(8, 0xA5);
      final saved = m.save();
      m.write(7, 30);
      m.write(8, 0);
      m.restore(saved);
      expect(m.video[30], 0xA5);
      expect(m.selectedByte, 31);
      expect(m.usedVideo, isTrue);

      final copy = fresh();
      for (final (port, value) in m.replay()) {
        copy.write(port, value);
      }
      expect(copy.video, m.video);
      expect(copy.selectedByte, m.selectedByte);

      m.reset();
      expect(m.video, everyElement(0));
      expect(m.usedVideo, isFalse);
    });

    test('keypad gives each press once, as ASCII', () {
      final k = Keypad(port: 5);
      expect(k.read(5), 0);
      k.press('#');
      expect(k.peek(5), 0x23);
      expect(k.read(5), 0x23);
      expect(k.read(5), 0);
    });

    test('keypad queues up to 8 presses, read in order', () {
      final k = Keypad(port: 5);
      for (final key in '123456789'.split('')) {
        k.press(key);
      }
      expect(k.queued.length, Keypad.queueSize, reason: 'the 9th is dropped');
      final saved = k.save();
      expect(String.fromCharCodes([for (int i = 0; i < 8; i++) k.read(5)]),
          '12345678');
      expect(k.read(5), 0);
      k.restore(saved);
      expect(k.pending, 0x31, reason: 'step-back brings the queue back');
      k.reset();
      expect(k.pending, isNull);
    });

    test('ports cannot be shared', () {
      expect(
        () => IoPorts([Keypad(port: 1), LedMatrix(rowPort: 1, dataPort: 2)]),
        throwsArgumentError,
      );
    });
  });

  group('DSKY', () {
    Dsky fresh() =>
        Dsky(cellPort: 9, dataPort: 10, lampPort: 11, keyPort: 12);

    test('digits from the one selected, wrapping after 23', () {
      final d = fresh();
      expect(d.text(0, Dsky.cells), ' ' * Dsky.cells);
      d.write(9, Dsky.r1);
      for (final c in '+00102'.codeUnits) {
        d.write(10, c);
      }
      expect(d.text(Dsky.r1, 6), '+00102');
      expect(d.read(9), Dsky.r2);
      d.write(9, 23);
      d.write(10, 0x37);
      d.write(10, 0x36);
      expect(d.text(23, 1), '7');
      expect(d.text(0, 1), '6', reason: 'wraps to digit 0');
      expect(d.read(10), 0x20, reason: 'IN reads the digit selected');
      d.write(10, 0x41); // not a DSKY character: shown blank
      expect(d.text(1, 1), ' ');
    });

    test('lamps, mode, and blanking', () {
      final d = fresh();
      d.write(11, 0xC0);
      expect(d.lampOn(Dsky.lamps.indexOf('PROG')), isTrue);
      expect(d.lampOn(Dsky.lamps.indexOf('RESTART')), isTrue);
      expect(d.lampOn(Dsky.lamps.indexOf('OPR ERR')), isFalse);
      d.write(9, 5);
      d.write(10, 0x38);
      d.write(12, 0x83);
      expect(d.compActy && d.flashing, isTrue);
      expect(d.interruptEnabled, isFalse);
      expect(d.text(0, Dsky.cells).trim(), isEmpty, reason: 'bit 7 blanks');
      expect(d.cell, 0);
      expect(d.lampBits, 0xC0, reason: 'blanking keeps the lamps');
    });

    test('keys are read once, and interrupt only when asked', () {
      final d = fresh();
      expect(d.read(12), 0);
      d.press('VERB');
      expect(d.interruptRequest, isFalse);
      d.write(12, 4);
      expect(d.interruptRequest, isTrue);
      expect(d.peek(12), 0x56);
      expect(d.read(12), 0x56);
      expect(d.read(12), 0);
      expect(d.interruptRequest, isFalse);
      for (final (key, code) in [('ENTR', 'E'), ('KEY REL', 'K'), ('−', '-')]) {
        d.press(key);
        expect(d.read(12), code.codeUnitAt(0));
      }
    });

    test('keys typed faster than read wait in order, up to 8', () {
      final d = fresh();
      for (final key in ['VERB', '1', '6', 'NOUN', '3', '6', 'ENTR', 'RSET']) {
        d.press(key);
      }
      d.press('0');
      expect(d.queued.length, Dsky.queueSize, reason: 'the 9th is dropped');
      d.write(12, 4);
      final saved = d.save();
      expect(String.fromCharCodes([for (int i = 0; i < 8; i++) d.read(12)]),
          'V16N36ER');
      expect(d.interruptRequest, isFalse);
      d.restore(saved);
      expect(d.pending, 0x56);
      expect(d.interruptRequest, isTrue);
    });

    test('step-back, reset and replay', () {
      final d = fresh();
      d.write(9, 2);
      for (final c in '1636'.codeUnits) {
        d.write(10, c);
      }
      d.write(11, 0x08);
      d.write(12, 2);
      final saved = d.save();
      d.write(12, 0x80);
      d.write(11, 0);
      d.restore(saved);
      expect(d.text(2, 4), '1636');
      expect(d.lampBits, 0x08);
      expect(d.flashing, isTrue);

      final copy = fresh();
      for (final (port, value) in d.replay()) {
        copy.write(port, value);
      }
      expect(copy.text(0, Dsky.cells), d.text(0, Dsky.cells));
      expect(copy.cell, d.cell);
      expect(copy.lampBits, d.lampBits);
      expect(copy.flashing, d.flashing);

      d.reset();
      expect(d.replay(), isEmpty);
      expect(d.lampBits, 0);
    });

    test('on ports 9-12 of the Extended CPU; a key reaches vector 0x14', () {
      final cpu = cpuWith('LDI 0x80\nOUT 12\nIN 12\nHLT');
      expect(cpu.io.deviceAt(9), isA<Dsky>());
      expect(cpu.io.deviceAt(12), isA<Dsky>());
      cpu.io.device<Dsky>()!.write(12, 4);
      cpu.io.device<Dsky>()!.press('RSET');
      expect(cpu.io.interruptRequest, isTrue);
    });
  });

  group('built-in device programs', () {
    test('LCD: Hello, world fills both lines', () {
      final cpu = runBuiltin('LCD: Hello, world');
      expect(cpu.halted, isTrue);
      final lcd = lcdOf(cpu);
      expect(lcd.displayOn, isTrue);
      expect(lcdLine(lcd, 0).trimRight(), 'Hello, world!');
      expect(lcdLine(lcd, 1).trimRight(), 'GlassBox CPU');
    });

    test('LCD: custom character draws a heart', () {
      final cpu = runBuiltin('LCD: custom character');
      expect(cpu.halted, isTrue);
      final lcd = lcdOf(cpu);
      expect(lcd.customGlyph(0), [0, 10, 31, 31, 31, 14, 4, 0]);
      expect(
        [for (int c = 0; c < 7; c++) lcd.charAt(0, c)],
        [...'I '.codeUnits, 0, ...' CPU'.codeUnits],
      );
    });

    test('LED matrix: smiley lights eight rows', () {
      final cpu = runBuiltin('LED matrix: smiley');
      expect(cpu.halted, isTrue);
      expect(matrixOf(cpu).rows, [
        0x3C, 0x42, 0xA5, 0x81, 0xA5, 0x99, 0x42, 0x3C, //
      ]);
    });

    test('Keypad echo writes each key once', () {
      final program = BuiltinProgramList.getByName('Keypad echo')!;
      final outputs = <int>[];
      final cpu = cpuWith(program.code)..onOutput = outputs.add;
      cpu.run(maxTicks: 300);
      for (final key in ['4', '2', '#']) {
        keypadOf(cpu).press(key);
        cpu.run(maxTicks: 300);
      }
      expect(cpu.halted, isFalse);
      expect(lcdLine(lcdOf(cpu), 0).trimRight(), '42#');
      expect(outputs, '42#'.codeUnits);
    });
  });
}

/// Runs built-in program [name] until it halts or [maxTicks] pass.
Cpu runBuiltin(String name, {int maxTicks = 20000}) {
  final program = BuiltinProgramList.getByName(name)!;
  final cpu = cpuWith(program.code);
  cpu.run(maxTicks: maxTicks);
  return cpu;
}
