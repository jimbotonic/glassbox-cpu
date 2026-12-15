import 'package:flutter_8_bit_cpu_simulator/audio/buzzer_sound.dart';
import 'package:flutter_8_bit_cpu_simulator/audio/tone.dart';
import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu_mode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/buzzer.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what the buzzer sound asks for.
class _FakeTone implements Tone {
  final calls = <String>[];

  @override
  void play(double hz) => calls.add('play ${hz.round()}');

  @override
  void blip(double hz) => calls.add('blip ${hz.round()}');

  @override
  void stop() => calls.add('stop');

  @override
  void dispose() => calls.add('dispose');
}

void main() {
  Cpu run(String source) {
    final cpu = Cpu(mode: CpuMode.extended)
      ..load(Assembler(mode: CpuMode.extended).assemble(source));
    cpu.run();
    return cpu;
  }

  group('buzzer on port 6', () {
    test('OUT 6 sets the note; reset and step-back undo it', () {
      final cpu = run('LDI 69\nOUT 6\nHLT');
      final buzzer = cpu.io.device<Buzzer>()!;
      expect(buzzer.note, 69);
      expect(cpu.io.replay(), contains((6, 69)));
      cpu.reset();
      expect(buzzer.note, 0);

      final again = Cpu(mode: CpuMode.extended)
        ..load(
          Assembler(mode: CpuMode.extended).assemble(
            'LDI 60\nOUT 6\n'
            'LDI 0\nOUT 6\nHLT',
          ),
        );
      again.stepInstruction();
      final before = again.snapshot();
      again.stepInstruction(); // OUT 6: C4
      expect(again.io.device<Buzzer>()!.note, 60);
      again.restore(before);
      expect(again.io.device<Buzzer>()!.note, 0);
    });

    test('IN 6 reads 0: the buzzer is output only', () {
      final cpu = run('LDI 72\nOUT 6\nIN 6\nHLT');
      expect(cpu.registerA, 0);
    });

    test('notes: frequency and names in each language', () {
      expect(Buzzer.frequency(69), 440);
      expect(Buzzer.frequency(81), closeTo(880, 1e-9));
      expect(Buzzer.frequency(60), closeTo(261.63, 0.01));
      addTearDown(() => L10n.debugSet(Lang.en));
      expect(Buzzer.noteName(60), 'C4');
      expect(Buzzer.noteName(70), 'A#4');
      L10n.debugSet(Lang.fr);
      expect(Buzzer.noteName(60), 'do4');
      expect(Buzzer.noteName(69), 'la4');
      L10n.debugSet(Lang.de);
      expect(Buzzer.noteName(71), 'H4');
    });
  });

  group('buzzer sound', () {
    late _FakeTone tone;
    late BuzzerSound sound;
    setUp(() {
      tone = _FakeTone();
      sound = BuzzerSound(tone);
      BuzzerSound.muted.value = false;
    });
    tearDown(() => BuzzerSound.muted.value = false);

    test('held while running, changed once per new note', () {
      sound.update(note: 69, running: true);
      sound.update(note: 69, running: true);
      sound.update(note: 81, running: true);
      sound.update(note: 0, running: true);
      expect(tone.calls, ['play 440', 'play 880', 'stop']);
    });

    test('paused: silent, except a blip when a step starts a note', () {
      sound.update(note: 69, running: true);
      sound.update(note: 69, running: false); // paused mid-note
      sound.update(note: 69, running: false); // nothing new
      sound.update(note: 81, running: false); // a step changed it
      expect(tone.calls, ['play 440', 'stop', 'blip 880']);
    });

    test('muted: nothing plays', () {
      BuzzerSound.muted.value = true;
      sound.update(note: 69, running: true);
      expect(tone.calls, isEmpty);
    });
  });
}
