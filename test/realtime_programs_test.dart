import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/buzzer.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/dsky.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/keypad.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/led_matrix.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/text_lcd.dart';
import 'package:flutter_test/flutter_test.dart';

/// The real-time built-ins (timer and interrupts), played the way a
/// student would: keys pressed, time let run, the devices read back.

/// A program's machine code and a CPU running it, as the editor opens it.
class _Run {
  final AssemblyResult assembled;
  final Cpu cpu;

  /// Lowest stack pointer seen: the stack wrote down to [lowestSp] + 1.
  int lowestSp = 0xFF;

  _Run._(this.assembled, this.cpu) {
    cpu.load(assembled.machineCode);
  }

  factory _Run(BuiltinProgramId id) {
    final program = BuiltinProgramList.all.firstWhere((p) => p.id == id);
    expect(program.interrupts, isTrue, reason: 'opening turns them on');
    return _Run._(
      Assembler(
        mode: program.mode,
        interrupts: true,
      ).assembleWithSourceMap(program.code),
      Cpu(mode: program.mode)..setInterrupts(true),
    );
  }

  List<int> get code => assembled.machineCode;

  void tick() {
    cpu.tick();
    if (cpu.stackPointer < lowestSp) lowestSp = cpu.stackPointer;
  }

  /// Runs [cycles] clock cycles, or until the CPU halts.
  void run(int cycles) {
    for (int i = 0; i < cycles && !cpu.halted; i++) {
      tick();
    }
  }

  /// Presses [key] and runs until the program has read it.
  void press(String key) {
    final keypad = cpu.io.device<Keypad>()!..press(key);
    for (int i = 0; i < 100000 && keypad.pending != null; i++) {
      tick();
    }
    expect(keypad.pending, isNull, reason: 'key $key was never read');
  }

  /// Presses the DSKY's [key] and runs until the program has read it.
  void pressDsky(String key) {
    final dsky = this.dsky..press(key);
    for (int i = 0; i < 100000 && dsky.pending != null; i++) {
      tick();
    }
    expect(dsky.pending, isNull, reason: 'DSKY key $key was never read');
  }

  Dsky get dsky => cpu.io.device<Dsky>()!;

  String line(int row) {
    final lcd = cpu.io.device<TextLcd>()!;
    return String.fromCharCodes([
      for (int c = 0; c < TextLcd.columns; c++) lcd.charAt(row, c),
    ]).trim();
  }

  int get note => cpu.io.device<Buzzer>()!.note;
  List<int> get matrix => cpu.io.device<LedMatrix>()!.rows;
  List<int> get video => cpu.io.device<LedMatrix>()!.video;
  int ram(String label) => cpu.ram[assembled.symbols[label.toUpperCase()]!];

  /// The stack never wrote over the program.
  void expectStackClear() => expect(
    lowestSp + 1,
    greaterThanOrEqualTo(code.length),
    reason:
        'stack reached 0x${(lowestSp + 1).toRadixString(16)}, program '
        'ends at 0x${code.length.toRadixString(16)}',
  );
}

/// Tenths of a second in a stopwatch reading such as 01:00.0.
int _tenths(String mmss) =>
    int.parse(mmss.substring(0, 2)) * 600 +
    int.parse(mmss.substring(3, 5)) * 10 +
    int.parse(mmss.substring(6));

int _bits(int byte) =>
    [for (int k = 0; k < 8; k++) (byte >> k) & 1].reduce((a, b) => a + b);

void main() {
  group('Reaction tester', () {
    test('GO, a quick press: tenths of a second and a rating', () {
      final r = _Run(BuiltinProgramId.reactionTester);
      r.run(2000);
      expect(r.line(0), 'PRESS A KEY');
      r.press('5');
      // Wait for GO: the beep starts with it.
      for (int i = 0; i < 20000 && r.note == 0; i++) {
        r.tick();
      }
      expect(r.note, 81, reason: 'GO beeps an A5');
      r.run(250); // 0.25 s at 1 kHz
      r.press('1');
      r.run(1500);
      expect(r.line(1), 'GO 0.2 S FAST!');
      expect(r.note, 0);
      r.expectStackClear();
    });

    test('a slower press is GOOD, and one second is asleep', () {
      final r = _Run(BuiltinProgramId.reactionTester);
      r.run(2000);
      r.press('5');
      for (int i = 0; i < 20000 && r.note == 0; i++) {
        r.tick();
      }
      r.run(420);
      r.press('1');
      r.run(1500);
      expect(r.line(1), 'GO 0.4 S GOOD');

      r.press('2'); // next round
      for (int i = 0; i < 20000 && r.note == 0; i++) {
        r.tick();
      }
      r.run(3000); // nobody presses
      expect(r.line(1), 'GO ZZZ');
    });

    test('a key before GO is too soon', () {
      final r = _Run(BuiltinProgramId.reactionTester);
      r.run(2000);
      r.press('5');
      r.run(500);
      r.press('1');
      r.run(1500);
      expect(r.line(1), 'TOO SOON');
      expect(r.note, 40);
    });

    test('a tick is 100 cycles: 1/10 s at 1 kHz', () {
      final r = _Run(BuiltinProgramId.reactionTester);
      r.run(2000);
      r.press('5');
      r.run(500);
      final first = r.ram('ticks');
      r.run(2000);
      expect(r.ram('ticks') - first, inInclusiveRange(19, 21));
    });
  });

  group('Stopwatch', () {
    test('runs, laps, stops and clears', () {
      final r = _Run(BuiltinProgramId.stopwatch);
      r.run(1000);
      expect(r.line(0), '00:00.0');
      r.press('A');
      r.run(12000);
      expect(_tenths(r.line(0)), inInclusiveRange(116, 121));
      r.press('B');
      r.run(1000);
      expect(r.line(1), startsWith('00:12'));
      r.run(60000);
      expect(r.line(0), startsWith('01:1'), reason: 'carries to minutes');
      r.press('A');
      r.run(500);
      final stopped = r.line(0);
      r.run(3000);
      expect(r.line(0), stopped);
      r.press('C');
      r.run(1000);
      expect(r.line(0), '00:00.0');
      expect(r.line(1), isEmpty);
      r.expectStackClear();
    });

    test('keeps time with the clock: within 1% over a minute', () {
      final r = _Run(BuiltinProgramId.stopwatch);
      r.run(300);
      r.press('A');
      r.run(60000);
      expect(_tenths(r.line(0)), inInclusiveRange(594, 606));
    });
  });

  group('Two tasks', () {
    test('both loops advance, each with its own A and flags', () {
      final r = _Run(BuiltinProgramId.twoTasks);
      final dots = <int>[];
      for (int i = 0; i < 30000; i++) {
        r.tick();
        final dot = r.matrix[3];
        if (dot != 0 && (dots.isEmpty || dots.last != dot)) dots.add(dot);
      }
      expect(r.cpu.outputRegister, greaterThan(10), reason: 'task 1');
      // Task 2's dot bounces: a whole sweep, one LED at a time.
      expect(dots.take(16), [
        128,
        64,
        32,
        16,
        8,
        4,
        2,
        1,
        2,
        4,
        8,
        16,
        32,
        64,
        128,
        64,
      ]);
      r.expectStackClear();
    });
  });

  group('Snake', () {
    /// Steers toward the dot, never straight back, and only into room
    /// the snake fits in: the free cells reachable from the next one.
    String? steer(_Run r) {
      final pos = r.ram('pos'), food = r.ram('food'), d = r.ram('d');
      final pr = pos ~/ 16, pc = pos % 16, fr = food ~/ 16, fc = food % 16;
      const steps = {'2': 240, '4': 255, '6': 1, '8': 16};
      bool lit(int cell) =>
          (r.video[cell >> 3] >> (7 - cell % 8)) & 1 == 1 && cell != food;
      int room(int from) {
        final seen = {from, pos};
        final todo = [from];
        while (todo.isNotEmpty) {
          final cell = todo.removeLast();
          for (final step in steps.values) {
            final next = (cell + step) & 0xFF;
            if (!lit(next) && seen.add(next)) todo.add(next);
          }
        }
        return seen.length - 1;
      }

      final length = r.ram('score') + 2;
      final wanted = [
        if (fr > pr) '8',
        if (fr < pr) '2',
        if (fc > pc) '6',
        if (fc < pc) '4',
        ...['2', '4', '6', '8'],
      ];
      String? best;
      var bestRoom = -1;
      for (final key in wanted) {
        final step = steps[key]!;
        final next = (pos + step) & 0xFF;
        if ((step + d) & 0xFF == 0 || lit(next)) continue;
        final space = room(next);
        if (space >= length) return step == d ? null : key;
        if (space > bestRoom) (best, bestRoom) = (key, space);
      }
      return best == null || steps[best] == d ? null : best;
    }

    test('eats, grows and scores; moves evenly', () {
      final r = _Run(BuiltinProgramId.snake);
      final gaps = <int>[];
      int lastPos = r.ram('pos'), since = 0;
      while (r.ram('score') < 5 && !r.cpu.halted && gaps.length < 300) {
        r.tick();
        since++;
        if (r.ram('pos') != lastPos) {
          lastPos = r.ram('pos');
          gaps.add(since);
          since = 0;
          final key = steer(r);
          if (key != null) r.cpu.io.device<Keypad>()!.press(key);
        }
      }
      r.run(600); // the step ends: score shown, new dot placed
      expect(r.ram('score'), 5);
      expect(r.cpu.outputRegister, 5, reason: 'score on the display');
      // The snake, 6 long after 5 dots, and a new dot.
      expect(r.video.map(_bits).reduce((a, b) => a + b), 7);
      expect(r.matrix, everyElement(0), reason: 'all on the 16x16 side');
      expect(gaps.skip(1).every((g) => g > 450 && g < 800), isTrue);
      r.expectStackClear();
    });

    test('grows past 16 cells on the 16x16 board', () {
      final r = _Run(BuiltinProgramId.snake);
      while (r.ram('score') < 20 && !r.cpu.halted) {
        final before = r.ram('pos');
        while (r.ram('pos') == before && !r.cpu.halted) {
          r.tick();
        }
        final key = steer(r);
        if (key != null) r.cpu.io.device<Keypad>()!.press(key);
      }
      r.run(600);
      expect(r.cpu.halted, isFalse, reason: 'still playing');
      expect(r.ram('score'), 20);
      // 21 cells of snake and a dot.
      expect(r.video.map(_bits).reduce((a, b) => a + b), 22);
      r.expectStackClear();
    });

    test('turning back on a long snake bites it', () {
      final r = _Run(BuiltinProgramId.snake);
      while (r.ram('score') < 2 && !r.cpu.halted) {
        final before = r.ram('pos');
        while (r.ram('pos') == before && !r.cpu.halted) {
          r.tick();
        }
        final key = steer(r);
        if (key != null) r.cpu.io.device<Keypad>()!.press(key);
      }
      final d = r.ram('d');
      r.press(switch (d) {
        1 => '4',
        255 => '6',
        16 => '2',
        _ => '8',
      });
      r.run(3000);
      expect(r.cpu.halted, isTrue);
      expect(r.note, 36, reason: 'a low C: lost');
    });
  });

  group('DSKY', () {
    void type(_Run r, String keys) {
      for (final k in keys.split(' ')) {
        r.pressDsky(k);
      }
      // The clock's handler takes most of the CPU at 1 kHz: the display
      // fills in a few thousand cycles.
      r.run(4000);
    }

    // The clock in RAM, and as R3 shows it: hundredths of a second.
    int clock(_Run r) {
      final at = r.assembled.symbols['CLOCK']!;
      return int.parse(String.fromCharCodes(r.cpu.ram.sublist(at + 1, at + 6)));
    }

    int r3(_Run r) => int.parse(r.dsky.text(Dsky.r3, 6).substring(1));

    test('VERB 16 NOUN 36 ENTR shows the mission clock in R3', () {
      final r = _Run(BuiltinProgramId.dsky);
      r.run(1000);
      expect(r.dsky.text(0, 6), '00    ');
      type(r, 'VERB 1 6 NOUN 3 6');
      expect(r.dsky.text(Dsky.verb, 4), '1636');
      type(r, '7');
      expect(r.dsky.text(Dsky.verb, 4), '1636', reason: 'NOUN is full');
      expect(r.dsky.text(Dsky.r3, 6), '      ');
      type(r, 'ENTR');
      final t0 = clock(r);
      expect(r.dsky.text(Dsky.r3, 1), '+');
      r.run(5000);
      // Hundredths of a second, counted a tenth at a time.
      expect(clock(r) - t0, inInclusiveRange(400, 600));
      expect(clock(r) % 10, 0);
      // R3 shows it a print behind at most.
      expect(r3(r), inInclusiveRange(clock(r) - 200, clock(r)));
      expect(r.dsky.text(Dsky.r1, 12), '            ');
      r.expectStackClear();
    });

    test('keys typed all at once wait their turn, and each digit shows '
        'within half a second at 1 kHz', () {
      final r = _Run(BuiltinProgramId.dsky);
      r.run(1000);
      for (final k in ['VERB', '1', '6', 'NOUN', '3', '6']) {
        r.dsky.press(k);
      }
      r.run(4000);
      expect(r.dsky.queued, isEmpty);
      expect(r.dsky.text(Dsky.verb, 4), '1636');
      r.pressDsky('RSET');
      r.run(3000);
      for (final k in ['VERB', '3']) {
        r.pressDsky(k);
        final start = r.cpu.cycles;
        while (r.dsky.text(Dsky.verb, 1) != k && r.cpu.cycles - start < 500) {
          r.tick();
        }
        if (k == '3') expect(r.dsky.text(Dsky.verb, 1), '3');
      }
      r.expectStackClear();
    });

    test('V35 is the lamp test; anything else is OPR ERR; RSET clears', () {
      final r = _Run(BuiltinProgramId.dsky);
      r.run(1000);
      type(r, 'VERB 3 5 ENTR');
      expect(r.dsky.text(0, Dsky.cells), '8' * Dsky.cells);
      expect(r.dsky.lampBits, 0xFF);
      expect(r.dsky.compActy, isTrue);
      expect(r.dsky.flashing, isTrue);
      type(r, 'RSET');
      expect(r.dsky.text(0, 6), '0035  ');
      expect(r.dsky.text(Dsky.r1, 18).trim(), isEmpty);
      expect(r.dsky.lampBits, 0);
      expect(r.dsky.flashing, isFalse);
      type(r, 'VERB 9 9 ENTR');
      expect(r.dsky.lampOn(3), isTrue, reason: 'OPR ERR');
      type(r, 'RSET VERB 1 6 NOUN 3 7 ENTR');
      expect(r.dsky.lampOn(3), isTrue, reason: 'V16 needs N36');
      expect(r.dsky.text(Dsky.r3, 6).trim(), isEmpty);
      r.expectStackClear();
    });
  });

  group('1202 alarm', () {
    test('calm, flooded, 1202, restart, and the Eagle lands', () {
      final r = _Run(BuiltinProgramId.alarm1202);
      int most = 0;
      bool busy = false;
      void watch(int cycles) {
        for (int i = 0; i < cycles && !r.cpu.halted; i++) {
          r.tick();
          final used = _bits(r.ram('bar'));
          if (used > most) most = used;
          if (r.dsky.compActy) busy = true;
        }
      }

      watch(3000);
      expect(r.dsky.text(0, 6), '630663', reason: 'P63, V06 N63');
      expect(most, lessThanOrEqualTo(1), reason: 'jobs keep up');
      expect(busy, isTrue, reason: 'COMP ACTY while a job runs');
      expect(r.dsky.lampBits, 0);
      r.pressDsky('1'); // the radar switch set wrong
      watch(8000);
      expect(most, 7, reason: 'every core set taken');
      expect(r.dsky.text(Dsky.verb, 4), '0509');
      expect(r.dsky.text(Dsky.r1, 6), ' 01202');
      expect(r.dsky.lampOn(6), isTrue, reason: 'PROG');
      expect(r.dsky.lampOn(7), isTrue, reason: 'RESTART');
      expect(r.dsky.flashing, isTrue);
      expect(int.parse(r.dsky.text(Dsky.r2 + 5, 1)), greaterThan(0));
      expect(r.note, 88);
      final altitude = r.cpu.outputRegister;
      expect(altitude, greaterThan(0));
      r.pressDsky('0');
      watch(2000);
      expect(r.dsky.lampBits, 0);
      expect(r.dsky.flashing, isFalse);
      watch(100000);
      expect(r.cpu.halted, isTrue);
      expect(r.dsky.text(Dsky.prog, 2), '68', reason: 'P68: landed');
      expect(r.dsky.compActy, isFalse);
      expect(r.cpu.outputRegister, 0);
      expect(r.note, 0);
      r.expectStackClear();
    });
  });
}
