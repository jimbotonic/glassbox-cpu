import 'dart:math' as math;

import '../../l10n/board_strings.dart';
import 'io_ports.dart';

/// A buzzer on one output port, playing one note at a time.
///
/// Writing to [port] sets the note: 0 is silent, 1-127 a MIDI note
/// number, where 60 is middle C (C4) and 69 the A at 440 Hz. A melody is
/// then a table of note numbers. The note sounds until the next write.
class Buzzer extends IoDevice {
  Buzzer({required this.port});

  final int port;

  /// The note sounding, 0 for silence.
  int get note => _note;
  int _note = 0;

  /// Frequency of MIDI [note] in Hz, in equal temperament.
  static double frequency(int note) =>
      440 * math.pow(2, (note - 69) / 12).toDouble();

  /// [note] as a name and octave, e.g. `A4`, in the current language's
  /// note names (`la4` in French).
  static String noteName(int note) =>
      '${tBoard.noteNames[note % 12]}${note ~/ 12 - 1}';

  @override
  String get name => tBoard.buzzer;

  @override
  List<int> get ports => [port];

  @override
  String portName(int port) => tBoard.buzzerPort;

  @override
  void write(int port, int value) => _note = value & 0x7F;

  /// Output only: an IN reads 0, as from an unconnected port.
  @override
  int read(int port) => 0;

  @override
  void reset() => _note = 0;

  @override
  Object? save() => _note;

  @override
  void restore(Object? state) => _note = state! as int;

  @override
  List<(int, int)> replay() => _note == 0 ? const [] : [(port, _note)];
}
