import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/keypad.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/led_matrix.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/text_lcd.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Algorithms and Games & projects built-in programs, run to the end,
/// with the keypad played by the test where a program needs it.

Cpu load(String name) {
  final program = BuiltinProgramList.getByName(name);
  expect(program, isNotNull, reason: 'no built-in program named "$name"');
  return Cpu(mode: program!.mode)
    ..load(Assembler(mode: program.mode).assemble(program.code));
}

String line(Cpu cpu, int row) {
  final lcd = cpu.io.device<TextLcd>()!;
  return String.fromCharCodes([
    for (int c = 0; c < TextLcd.columns; c++) lcd.charAt(row, c),
  ]).trimRight();
}

/// Runs until the CPU halts or [maxTicks] cycles have passed.
void run(Cpu cpu, {int maxTicks = 200000}) {
  for (int i = 0; i < maxTicks && !cpu.halted; i++) {
    cpu.tick();
  }
}

/// Presses [key], then runs until the program has read it and [settle]
/// more cycles have passed, so the screen shows the answer.
void press(Cpu cpu, String key, {int settle = 6000}) {
  final keypad = cpu.io.device<Keypad>()!..press(key);
  for (int i = 0; i < 200000 && keypad.pending != null; i++) {
    cpu.tick();
  }
  expect(keypad.pending, isNull, reason: 'key $key was never read');
  for (int i = 0; i < settle && !cpu.halted; i++) {
    cpu.tick();
  }
}

void main() {
  test('every new program leaves room for the stack', () {
    for (final program in [
      ...BuiltinProgramList.algorithmPrograms,
      ...BuiltinProgramList.projectPrograms,
    ]) {
      // Interrupt programs: realtime_programs_test watches their stack.
      if (program.interrupts) continue;
      final code = Assembler(mode: program.mode).assemble(program.code);
      // The stack grows down from 0xFF; these programs nest two calls.
      expect(code.length, lessThanOrEqualTo(0xF8), reason: program.name);
    }
  });

  test('Overflow (200 + 100) outputs 44, then 1 for the carry', () {
    final outputs = <int>[];
    final cpu = load('Overflow (200 + 100)')..onOutput = outputs.add;
    run(cpu);
    expect(cpu.halted, isTrue);
    expect(outputs, [44, 1]);
  });

  group('algorithms', () {
    test('Binary to decimal shows 10101101 and 173', () {
      final outputs = <int>[];
      final cpu = load('Binary to decimal (LCD)')..onOutput = outputs.add;
      run(cpu);
      expect(cpu.halted, isTrue);
      expect(line(cpu, 0), '10101101');
      expect(line(cpu, 1), '173');
      expect(outputs, [173]);
    });

    test('Caesar cipher encrypts with a shift of 3', () {
      final cpu = load('Caesar cipher (LCD)');
      run(cpu);
      expect(cpu.halted, isTrue);
      expect(line(cpu, 0), 'VENI VIDI VICI');
      expect(line(cpu, 1), 'YHQL YLGL YLFL');
    });

    test('Caesar cipher wraps Z round to A', () {
      final program = BuiltinProgramList.getByName('Caesar cipher (LCD)')!;
      final code = program.code
          .replaceFirst('"VENI VIDI VICI"', '"XYZ ABC"')
          .replaceFirst('key2:   .db 3', 'key2:   .db 23');
      final cpu = Cpu(mode: program.mode)
        ..load(Assembler(mode: program.mode).assemble(code));
      run(cpu);
      expect(line(cpu, 1), 'UVW XYZ');
    });

    test('Bubble sort leaves the bars sorted on the matrix', () {
      final cpu = load('Bubble sort (self-modifying)');
      final matrix = cpu.io.device<LedMatrix>()!;
      run(cpu, maxTicks: 400000);
      expect(cpu.halted, isTrue);
      // Bar n lights the n leftmost LEDs: 1 to 8, top to bottom.
      expect(matrix.rows, [
        for (int n = 1; n <= 8; n++) (0xFF << (8 - n)) & 0xFF,
      ]);
    });
  });

  group('games & projects', () {
    test('Code lock opens on 1969', () {
      final cpu = load('Code lock (keypad)');
      run(cpu, maxTicks: 3000);
      expect(line(cpu, 0), 'CODE:');
      for (final k in ['1', '9', '6', '9']) {
        press(cpu, k);
      }
      expect(line(cpu, 0), 'CODE: ****');
      expect(line(cpu, 1), 'OPEN');
    });

    test('Code lock refuses a wrong code only after four digits', () {
      final cpu = load('Code lock (keypad)');
      press(cpu, '2'); // wrong at once ...
      expect(line(cpu, 1), isEmpty, reason: 'no early verdict');
      for (final k in ['9', '6', '9']) {
        press(cpu, k);
      }
      expect(line(cpu, 1), 'WRONG CODE');
      press(cpu, '#'); // any key: try again
      expect(line(cpu, 0), 'CODE:');
      for (final k in ['1', '9', '6', '9']) {
        press(cpu, k);
      }
      expect(line(cpu, 1), 'OPEN');
    });

    test('Guess the number is won by binary search in 7 tries', () {
      final cpu = load('Guess the number (keypad)');
      run(cpu, maxTicks: 3777); // any moment: it picks the number
      press(cpu, '*');
      expect(line(cpu, 0), 'GUESS 1-99:');

      int lo = 1, hi = 99, tries = 0;
      while (true) {
        final g = (lo + hi) ~/ 2;
        tries++;
        press(cpu, '${g ~/ 10}');
        press(cpu, '${g % 10}');
        final answer = line(cpu, 1);
        if (answer == 'FOUND IT!') break;
        if (answer == 'HIGHER') {
          lo = g + 1;
        } else {
          expect(answer, 'LOWER');
          hi = g - 1;
        }
        expect(tries, lessThan(7));
      }
      expect(cpu.halted, isTrue);
    });

    test('Guess the number ignores keys that are not digits', () {
      final cpu = load('Guess the number (keypad)');
      press(cpu, '1');
      for (final k in ['A', '#', '5', '0']) {
        press(cpu, k);
      }
      expect(line(cpu, 0), 'GUESS 1-99: 50');
    });

    /// Reads H, V and F from line 1 of the lander: `H120 V010 F040`.
    ({int h, int v, int f}) status(Cpu cpu) {
      final m = RegExp(
        r'^H(\d{3}) V(\d{3}) F(\d{3})$',
      ).firstMatch(line(cpu, 0));
      expect(m, isNotNull, reason: 'line 1 is "${line(cpu, 0)}"');
      return (
        h: int.parse(m!.group(1)!),
        v: int.parse(m.group(2)!),
        f: int.parse(m.group(3)!),
      );
    }

    test('Lunar landing: free fall crashes', () {
      final cpu = load('Lunar landing (Apollo 11)');
      run(cpu, maxTicks: 20000);
      expect(status(cpu), (h: 120, v: 10, f: 40));
      expect(line(cpu, 1), 'BURN 0-9?');
      while (!cpu.halted) {
        press(cpu, '0');
      }
      expect(line(cpu, 1), 'CRASH! SPEED 024');
    });

    test('Lunar landing: wait, then brake, and the Eagle lands', () {
      final cpu = load('Lunar landing (Apollo 11)');
      run(cpu, maxTicks: 20000);
      while (!cpu.halted) {
        final s = status(cpu);
        // Distance needed to brake from s.v down to 3 at full burn.
        int d = 0, v = s.v;
        while (v > 3) {
          v = v + 2 - 9;
          if (v > 0) d += v;
        }
        final burn = d + s.v >= s.h - 2 ? (s.v + 2 - 3).clamp(0, 9) : 0;
        press(cpu, '$burn');
      }
      expect(line(cpu, 1), 'EAGLE HAS LANDED');
    });

    test('Lunar landing: a burn is capped by the fuel left', () {
      final cpu = load('Lunar landing (Apollo 11)');
      for (int i = 0; i < 5; i++) {
        press(cpu, '9'); // 45 > 40 units
      }
      final s = status(cpu);
      expect(s.f, 0);
    });
  });
}
